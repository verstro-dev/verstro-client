import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/probe_protocol.dart';
import 'package:fl_clash/verstro/connection/probe_adapter.dart';
import 'package:fl_clash/verstro/connection/native_probe_transport.dart';
import 'package:fl_clash/verstro/connection/owned_probe_source.dart';

const nonce = '0123456789abcdef0123456789abcdef';
final watch = Stopwatch()..start();
int clock() => watch.elapsedMilliseconds + 1;
ProbeRequest request({
  String host = 'probe.test',
  IpFamily family = IpFamily.ipv4,
  int timeout = 1500,
  int dnsTimeout = 1000,
}) {
  final now = clock();
  return ProbeRequest(
    origin: 'https://$host',
    nonce: nonce,
    family: family,
    deadlineMs: now + timeout,
    dnsDeadlineMs: now + (dnsTimeout < timeout ? dnsTimeout : timeout),
  );
}

final baseline = ProbeEgressBaseline({
  IpFamily.ipv4: {'203.0.113.7'},
  IpFamily.ipv6: {'2001:db8::7'},
}, version: 1);
List<int> payload([IpFamily family = IpFamily.ipv4, String echo = nonce]) =>
    utf8.encode(
      jsonEncode({
        'schema': 'verstro.connectivity-observation/v1',
        'nonce': echo,
        'observed_ip': family == IpFamily.ipv4 ? '203.0.113.7' : '2001:db8::7',
        'ip_family': family == IpFamily.ipv4 ? 4 : 6,
        'source': 'cloudflare_edge_peer',
      }),
    );
void headers(HttpResponse response) {
  response.headers.set('content-type', 'application/json');
  response.headers.set('cache-control', 'no-store');
  response.headers.set('cdn-cache-control', 'no-store');
}

class LooseOverrides extends HttpOverrides {
  int calls = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    calls++;
    return super.createHttpClient(context)
      ..badCertificateCallback = ((_, _, _) => true)
      ..findProxy = (_) => 'PROXY 127.0.0.1:1';
  }
}

// 回环来源是显式合成注入，不是实际 TUN 验证；另有缺来源反例。
class SyntheticPath implements ProbePathSource, ProbePathLease {
  final calls = <String>[];
  int reads = 0;
  int failRead = 0;
  bool prepared = true;
  RawSocket? bound;
  Completer<bool>? waitingBind;
  @override
  ProbePathLease open(ProbeRequest r) => this;
  @override
  Future<bool> prepare() async {
    calls.add('prepare');
    return prepared;
  }

  @override
  Future<bool> bind(RawSocket s) async {
    calls.add('bind');
    bound = s;
    return waitingBind == null ? true : await waitingBind!.future;
  }

  @override
  Future<bool> confirm() async {
    calls.add('read');
    return ++reads != failRead;
  }

  @override
  Future<void> close() async {
    calls.add('release');
  }
}

void main() {
  late Directory certDir;
  late List<int> certificate;
  late SecurityContext serverContext;
  setUpAll(() async {
    certDir = await Directory('.dart_tool').createTemp('probe-loopback-');
    final config = File('${certDir.path}/cert.cnf');
    await config.writeAsString(
      '[req]\ndistinguished_name=dn\nx509_extensions=ext\nprompt=no\n[dn]\nCN=probe.test\n[ext]\nsubjectAltName=DNS:probe.test\nbasicConstraints=critical,CA:TRUE\nkeyUsage=critical,keyCertSign,digitalSignature,keyEncipherment\nextendedKeyUsage=serverAuth\n',
    );
    final result = await Process.run('openssl', [
      'req',
      '-x509',
      '-newkey',
      'rsa:2048',
      '-nodes',
      '-days',
      '2',
      '-config',
      config.path,
      '-keyout',
      '${certDir.path}/key.pem',
      '-out',
      '${certDir.path}/cert.pem',
    ]);
    expect(result.exitCode, 0, reason: '本地临时测试证书生成失败');
    certificate = await File('${certDir.path}/cert.pem').readAsBytes();
    serverContext = SecurityContext()
      ..useCertificateChainBytes(certificate)
      ..usePrivateKey('${certDir.path}/key.pem');
  });
  tearDownAll(() async {
    await certDir.delete(recursive: true);
  });

  Future<HttpServer> serve(
    void Function(HttpRequest) handler, {
    bool ipv6 = false,
  }) async {
    final server = await HttpServer.bindSecure(
      ipv6 ? InternetAddress.loopbackIPv6 : InternetAddress.loopbackIPv4,
      0,
      serverContext,
    );
    final subscription = server.listen(handler, onError: (Object _) {});
    addTearDown(() async {
      await server.close(force: true);
      await subscription.cancel();
    });
    return server;
  }

  NativeProbeTransport transport(
    HttpServer server, {
    bool trusted = true,
    bool withoutPath = false,
    ProbePathSource? pathSource,
    Future<List<InternetAddress>> Function(String, InternetAddressType)? lookup,
  }) => NativeProbeTransport.loopbackTest(
    clockMilliseconds: clock,
    port: server.port,
    pathSource: withoutPath ? null : (pathSource ?? SyntheticPath()),
    trustedCertificate: trusted ? certificate : null,
    lookup: lookup,
  );
  Future<ProbeOutcome> outcome(
    NativeProbeTransport transport,
    ProbeRequest req,
  ) async {
    final exchange = transport.open(req);
    addTearDown(exchange.close);
    final response = await exchange.response;
    final value = await decodeProbeResponse(
      response,
      nonce: req.nonce,
      family: req.family,
      baseline: baseline,
    );
    await exchange.close();
    return value;
  }

  for (final family in IpFamily.values) {
    test('可信TLS回环 ${family.name}：固定请求、严格证书、按族连接', () async {
      final seen = Completer<HttpRequest>();
      InternetAddressType? receivedType;
      final server = await serve((r) {
        receivedType = r.connectionInfo!.remoteAddress.type;
        seen.complete(r);
        headers(r.response);
        r.response.add(payload(family));
        unawaited(r.response.close());
      }, ipv6: family == IpFamily.ipv6);
      final exchange = transport(server).open(request(family: family));
      addTearDown(exchange.close);
      final response = await exchange.response;
      expect(response.dnsVerified, isTrue);
      expect(response.tlsVerified, isTrue);
      expect(
        (await decodeProbeResponse(
          response,
          nonce: nonce,
          family: family,
          baseline: baseline,
        )).egress,
        ProbeCheck.passed,
      );
      final received = await seen.future;
      expect(received.method, 'GET');
      expect(received.uri.toString(), '/v1/observe');
      expect(received.headers.value('host'), 'probe.test');
      expect(received.headers.value('accept-encoding'), 'identity');
      expect(received.headers.value('x-verstro-probe-nonce'), nonce);
      for (final name in [
        'authorization',
        'cookie',
        'origin',
        'proxy-authorization',
      ]) {
        expect(received.headers.value(name), isNull);
      }
      expect(
        receivedType,
        family == IpFamily.ipv4
            ? InternetAddressType.IPv4
            : InternetAddressType.IPv6,
      );
      await exchange.close();
      await exchange.close();
    });
  }
  test('宽松全局HttpOverrides不能绕过不可信证书或设置代理', () async {
    var requests = 0;
    final server = await serve((r) {
      requests++;
      unawaited(r.response.close());
    });
    final loose = LooseOverrides();
    await HttpOverrides.runWithHttpOverrides(() async {
      final value = await outcome(transport(server, trusted: false), request());
      expect(value.payload, ProbeCheck.failed);
    }, loose);
    expect(loose.calls, 0);
    expect(requests, 0);
  });
  test('可信证书仍拒绝不匹配hostname', () async {
    var requests = 0;
    final server = await serve((r) {
      requests++;
      unawaited(r.response.close());
    });
    expect(
      (await outcome(transport(server), request(host: 'wrong.test'))).payload,
      ProbeCheck.failed,
    );
    expect(requests, 0);
  });
  test('没有匹配地址族不跨族fallback', () async {
    var requests = 0;
    final server = await serve((r) {
      requests++;
      unawaited(r.response.close());
    });
    final t = transport(
      server,
      lookup: (_, _) async => [InternetAddress.loopbackIPv6],
    );
    expect((await outcome(t, request())).payload, ProbeCheck.failed);
    expect(requests, 0);
  });
  test('测试入口拒绝真实域名和非回环解析地址', () async {
    final server = await serve((r) {
      fail('不得发出请求');
    });
    expect(
      (await outcome(transport(server), request(host: 'example.com'))).payload,
      ProbeCheck.failed,
    );
    final t = transport(
      server,
      lookup: (_, _) async => [InternetAddress('203.0.113.8')],
    );
    expect((await outcome(t, request())).payload, ProbeCheck.failed);
  });
  test('已到deadline不得调用resolver', () async {
    var calls = 0;
    final server = await serve((r) {
      fail('不得发出请求');
    });
    final t = transport(
      server,
      lookup: (_, _) async {
        calls++;
        return [];
      },
    );
    expect((await outcome(t, request(timeout: 0))).payload, ProbeCheck.failed);
    expect(calls, 0);
  });
  test('DNS超时立即失败但close等待resolver，迟到结果不拨号', () async {
    var requests = 0;
    final server = await serve((r) {
      requests++;
      unawaited(r.response.close());
    });
    final pending = Completer<List<InternetAddress>>();
    final started = Completer<void>();
    final t = transport(
      server,
      lookup: (_, _) {
        started.complete();
        return pending.future;
      },
    );
    final exchange = t.open(request(dnsTimeout: 40));
    await started.future;
    final response = await exchange.response.timeout(
      const Duration(seconds: 1),
    );
    expect(response.dnsVerified, isFalse);
    var closed = false;
    final closing = exchange.close().then((_) {
      closed = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(closed, isFalse);
    pending.complete([InternetAddress.loopbackIPv4]);
    await closing;
    expect(requests, 0);
  });
  test('DNS异常只返回固定失败，无原始异常外泄', () async {
    final server = await serve((r) {
      fail('不得发出请求');
    });
    final t = transport(
      server,
      lookup: (_, _) async => throw StateError('SECRET_IP_NONCE'),
    );
    expect((await outcome(t, request())).payload, ProbeCheck.failed);
  });
  test('重定向不跟随且不重试', () async {
    var requests = 0;
    final server = await serve((r) {
      requests++;
      r.response.statusCode = 302;
      r.response.headers.set('location', 'https://probe.test/other');
      unawaited(r.response.close());
    });
    expect(
      (await outcome(transport(server), request())).payload,
      ProbeCheck.failed,
    );
    expect(requests, 1);
  });
  for (final compressed in [false, true]) {
    test('超大${compressed ? "gzip编码" : "普通"}body关闭传输', () async {
      final server = await serve((r) {
        headers(r.response);
        final bytes = List<int>.filled(4097, 32);
        if (compressed) {
          r.response.headers.set('content-encoding', 'gzip');
          r.response.add(gzip.encode(bytes));
        } else {
          r.response.add(bytes);
        }
        unawaited(r.response.close());
      });
      expect(
        (await outcome(transport(server), request())).payload,
        ProbeCheck.failed,
      );
    });
  }
  test('即使完整gzip响应也明确拒绝', () async {
    final server = await serve((r) {
      headers(r.response);
      r.response.headers.set('content-encoding', 'gzip');
      r.response.add(gzip.encode(payload()));
      unawaited(r.response.close());
    });
    expect(
      (await outcome(transport(server), request())).payload,
      ProbeCheck.failed,
    );
  });
  for (final manual in [false, true]) {
    test('慢TLS握手${manual ? "主动取消" : "截止"}：服务端实际收到EOF', () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final accepted = Completer<Socket>();
      final eof = Completer<void>();
      final subscription = server.listen((s) {
        accepted.complete(s);
        s.listen(
          (_) {},
          onDone: () {
            if (!eof.isCompleted) eof.complete();
          },
          onError: (Object _) {
            if (!eof.isCompleted) eof.complete();
          },
        );
      });
      addTearDown(() async {
        if (accepted.isCompleted) (await accepted.future).destroy();
        await server.close();
        await subscription.cancel();
      });
      final t = NativeProbeTransport.loopbackTest(
        clockMilliseconds: clock,
        port: server.port,
        trustedCertificate: certificate,
      );
      final exchange = t.open(request(timeout: manual ? 1500 : 150));
      await accepted.future;
      if (manual) await exchange.close().timeout(const Duration(seconds: 1));
      final response = await exchange.response.timeout(
        const Duration(seconds: 1),
      );
      expect(response.tlsVerified, isFalse);
      await exchange.close().timeout(const Duration(seconds: 1));
      await eof.future.timeout(const Duration(seconds: 1));
    });
  }
  for (final sendHeaders in [false, true]) {
    test('慢${sendHeaders ? "body" : "headers"}由总deadline停止', () async {
      final server = await serve((r) {
        if (sendHeaders) {
          headers(r.response);
          r.response.write('{');
          unawaited(r.response.flush().catchError((Object _) {}));
        }
      });
      expect(
        (await outcome(transport(server), request(timeout: 150))).payload,
        ProbeCheck.failed,
      );
    });
  }
  test('立即close不进入DNS且重复close返回同一Future', () async {
    var calls = 0;
    final server = await serve((r) {
      fail('不得发请求');
    });
    final t = transport(
      server,
      lookup: (_, _) async {
        calls++;
        return [];
      },
    );
    final exchange = t.open(request());
    final closing = exchange.close();
    expect(identical(closing, exchange.close()), isTrue);
    await closing;
    expect((await exchange.response).status, 0);
    expect(calls, 0);
  });
  test('DNS取消后的迟到异常被消费且不会重新拨号', () async {
    final server = await serve((r) {
      fail('不得发请求');
    });
    final pending = Completer<List<InternetAddress>>();
    final started = Completer<void>();
    final t = transport(
      server,
      lookup: (_, _) {
        started.complete();
        return pending.future;
      },
    );
    final exchange = t.open(request());
    await started.future;
    final closing = exchange.close();
    pending.completeError(StateError('SECRET_LATE_DNS'));
    await closing;
    expect((await exchange.response).status, 0);
  });
  for (final mode in ['cancel', 'deadline', 'overflow']) {
    test('真实TLS body $mode关闭后服务端收到EOF', () async {
      final server = await SecureServerSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
        serverContext,
      );
      final seen = Completer<void>();
      final eof = Completer<void>();
      final peers = <Socket>[];
      final sub = server.listen((socket) {
        peers.add(socket);
        var sent = false;
        socket.listen(
          (_) {
            if (sent) return;
            sent = true;
            socket.write(
              'HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nCache-Control: no-store\r\nCDN-Cache-Control: no-store\r\nContent-Length: 99999\r\n\r\n',
            );
            socket.add(List.filled(mode == 'overflow' ? 4097 : 1, 32));
            unawaited(
              socket.flush().then((_) {
                seen.complete();
              }),
            );
          },
          onDone: () {
            if (!eof.isCompleted) eof.complete();
          },
          onError: (Object _) {
            if (!eof.isCompleted) eof.complete();
          },
        );
      }, onError: (Object _) {});
      addTearDown(() async {
        for (final s in peers) {
          s.destroy();
        }
        await server.close();
        await sub.cancel();
      });
      final t = NativeProbeTransport.loopbackTest(
        clockMilliseconds: clock,
        port: server.port,
        trustedCertificate: certificate,
      );
      final exchange = t.open(
        request(timeout: mode == 'deadline' ? 150 : 1500),
      );
      await seen.future;
      final response = await exchange.response;
      if (mode == 'cancel') await exchange.close();
      expect(
        (await decodeProbeResponse(
          response,
          nonce: nonce,
          family: IpFamily.ipv4,
          baseline: baseline,
        )).payload,
        ProbeCheck.failed,
      );
      await exchange.close();
      await eof.future.timeout(const Duration(seconds: 1));
    });
  }
  ProbeAdapter adapter(NativeProbeTransport transport, {int timeout = 1500}) =>
      ProbeAdapter(
        clockMilliseconds: clock,
        origin: 'https://probe.test',
        baseline: baseline,
        policy: ConnectionProbePolicy(
          version: 1,
          egressBaselineVersion: 1,
          egressValidUntilMs: clock() + 10000,
          requiredFamilies: {IpFamily.ipv4},
          probeTimeoutMs: timeout,
        ),
        open: transport.open,
      );
  const context = ConnectionContext(
    configurationRevision: 1,
    networkEpoch: 1,
    accountEpoch: 1,
  );
  test('原生回环加合成路径才产生本地available，不产生服务端首连', () async {
    final server = await serve((r) {
      headers(r.response);
      r.response.add(
        payload(IpFamily.ipv4, r.headers.value('x-verstro-probe-nonce')!),
      );
      unawaited(r.response.close());
    });
    final a = adapter(transport(server));
    addTearDown(a.dispose);
    final session = a.start(context);
    a.engineRunning(session);
    a.tunnelConfirmed(session);
    await a.verify(session, configurationConfirmed: true);
    expect(a.snapshot.phase, ConnectionPhase.available);
    expect(a.snapshot.serverVerifiedFirstConnection, isFalse);
  });
  test('回环HTTP200和配置门仍不能替代实际路径来源', () async {
    final server = await serve((r) {
      headers(r.response);
      r.response.add(
        payload(IpFamily.ipv4, r.headers.value('x-verstro-probe-nonce')!),
      );
      unawaited(r.response.close());
    });
    final a = adapter(transport(server, withoutPath: true));
    addTearDown(a.dispose);
    final session = a.start(context);
    a.engineRunning(session);
    a.tunnelConfirmed(session);
    await a.verify(session, configurationConfirmed: true);
    expect(a.snapshot.phase, ConnectionPhase.limited);
    expect(a.snapshot.reason, ConnectionReason.pathUnverified);
  });
  test('真实socket绑定先于TLS后路径读取，body末次失效不能成功', () async {
    final source = SyntheticPath()..failRead = 3;
    final server = await serve((r) {
      expect(source.reads, 1);
      headers(r.response);
      r.response.add(payload());
      unawaited(r.response.close());
    });
    final t = transport(server, pathSource: source);
    final e = t.open(request());
    final response = await e.response;
    final result = await decodeProbeResponse(
      response,
      nonce: nonce,
      family: IpFamily.ipv4,
      baseline: baseline,
    );
    expect(result.payload, ProbeCheck.failed);
    await e.close();
    expect(source.calls, [
      'prepare',
      'bind',
      'read',
      'read',
      'read',
      'release',
    ]);
    expect(source.bound, isNotNull);
  });
  test('取消等待真实bind RPC收口且不发HTTP，不以timeout开新轮', () async {
    final source = SyntheticPath()..waitingBind = Completer<bool>();
    final server = await serve((r) {
      fail('cancelled bind must not send HTTP');
    });
    final e = transport(server, pathSource: source).open(request());
    while (source.bound == null) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    var drained = false;
    final close = e.close().then((_) {
      drained = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 15));
    expect(drained, false);
    source.waitingBind!.complete(true);
    await close.timeout(const Duration(seconds: 1));
    expect(source.calls, ['prepare', 'bind', 'release']);
    expect((await e.response).pathVerified, false);
  });
  test('缺TUN或路径确认不调用原生resolver', () async {
    var lookups = 0;
    final server = await serve((r) {
      fail('不得发请求');
    });
    final t = transport(
      server,
      lookup: (_, _) async {
        lookups++;
        return [];
      },
    );
    final a = adapter(t);
    addTearDown(a.dispose);
    final session = a.start(context);
    a.engineRunning(session);
    await a.verify(session, configurationConfirmed: true);
    expect(lookups, 0);
    a.tunnelConfirmed(session);
    await a.verify(session);
    expect(lookups, 0);
  });
  for (final cancel in [false, true]) {
    test('原生慢body ${cancel ? "disconnect" : "timeout"}不能available', () async {
      final seen = Completer<void>();
      final server = await serve((r) {
        headers(r.response);
        r.response.write('{');
        unawaited(r.response.flush().then((_) => seen.complete()));
      });
      final a = adapter(transport(server), timeout: cancel ? 1500 : 150);
      addTearDown(a.dispose);
      final session = a.start(context);
      a.engineRunning(session);
      a.tunnelConfirmed(session);
      final verifying = a.verify(session, configurationConfirmed: true);
      await seen.future;
      if (cancel) a.disconnect();
      await verifying.timeout(const Duration(seconds: 1));
      expect(
        a.snapshot.phase,
        cancel ? ConnectionPhase.disconnected : ConnectionPhase.limited,
      );
    });
  }
  test('过大HTTP头在SDK解析前受16KiB总明文预算限制', () async {
    final server = await serve((r) {
      headers(r.response);
      r.response.headers.set('x-oversized', 'x' * 20000);
      r.response.add(payload());
      unawaited(r.response.close());
    });
    expect(
      (await outcome(transport(server), request())).payload,
      ProbeCheck.failed,
    );
  });
  for (final integrated in [false, true]) {
    test(
      '截断gzip不能${integrated ? "令adapter available" : "通过payload"}',
      () async {
        final server = await serve((r) {
          headers(r.response);
          r.response.headers.set('content-encoding', 'gzip');
          final bytes = gzip.encode(
            payload(IpFamily.ipv4, r.headers.value('x-verstro-probe-nonce')!),
          );
          r.response.add(bytes.sublist(0, bytes.length - 8));
          unawaited(r.response.close());
        });
        if (integrated) {
          final a = adapter(transport(server));
          addTearDown(a.dispose);
          final session = a.start(context);
          a.engineRunning(session);
          a.tunnelConfirmed(session);
          await a.verify(session, configurationConfirmed: true);
          expect(a.snapshot.phase, ConnectionPhase.limited);
        } else {
          expect(
            (await outcome(transport(server), request())).payload,
            ProbeCheck.failed,
          );
        }
      },
    );
  }
  for (final encoding in ['identity', 'br', 'deflate', 'identity, identity']) {
    test('Content-Encoding=$encoding仅明确identity可接受', () async {
      final server = await serve((r) {
        headers(r.response);
        r.response.headers.set('content-encoding', encoding);
        r.response.add(payload());
        unawaited(r.response.close());
      });
      expect(
        (await outcome(transport(server), request())).payload,
        encoding == 'identity' ? ProbeCheck.passed : ProbeCheck.failed,
      );
    });
  }
}
