import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/probe_protocol.dart';
import 'package:fl_clash/verstro/connection/probe_adapter.dart';

const context = ConnectionContext(
  configurationRevision: 1,
  networkEpoch: 1,
  accountEpoch: 1,
);
const changed = ConnectionContext(
  configurationRevision: 2,
  networkEpoch: 2,
  accountEpoch: 2,
);

class FakeExchange implements ProbeExchange {
  final pending = Completer<ProbeResponse>();
  final Completer<void>? closing;
  final bool closeFails;
  final bool closeFailsAfterWait;
  int closes = 0;
  FakeExchange({
    this.closing,
    this.closeFails = false,
    this.closeFailsAfterWait = false,
  });
  @override
  Future<ProbeResponse> get response => pending.future;
  @override
  Future<void> close() async {
    closes++;
    if (closeFails) {
      throw StateError('RAW_CLOSE');
    }
    if (closing != null) {
      await closing!.future;
    }
    if (closeFailsAfterWait) {
      throw StateError('RAW_LATE_CLOSE');
    }
  }

  void succeed(
    ProbeRequest request, {
    bool tls = true,
    bool dns = true,
    bool path = true,
    String? nonce,
  }) {
    pending.complete(
      ProbeResponse(
        status: 200,
        headers: {
          'content-type': ['application/json'],
          'cache-control': ['no-store'],
          'cdn-cache-control': ['no-store'],
        },
        dnsVerified: dns,
        pathVerified: path,
        tlsVerified: tls,
        body: ProbeBody.fromBytes(
          utf8.encode(
            jsonEncode({
              'schema': 'verstro.connectivity-observation/v1',
              'nonce': nonce ?? request.nonce,
              'source': 'cloudflare_edge_peer',
              'ip_family': request.family == IpFamily.ipv4 ? 4 : 6,
              'observed_ip': request.family == IpFamily.ipv4
                  ? '8.8.8.8'
                  : '2606:4700:4700::1111',
            }),
          ),
        ),
      ),
    );
  }
}

void main() {
  test('前置配置断言不能替代本轮 socket 路径', () async {
    final p = ConnectionProbePolicy(
      version: 1,
      egressBaselineVersion: 1,
      egressValidUntilMs: 100000,
      requiredFamilies: {IpFamily.ipv4},
    );
    final a = ProbeAdapter(
      clockMilliseconds: () => 1,
      policy: p,
      origin: 'https://probe.test',
      baseline: ProbeEgressBaseline({
        IpFamily.ipv4: {'8.8.8.8'},
      }, version: 1),
      open: (r) {
        final e = FakeExchange();
        e.succeed(r, path: false);
        return e;
      },
    );
    final s = a.start(context);
    a.engineRunning(s);
    a.tunnelConfirmed(s);
    await a.verify(s, configurationConfirmed: true);
    expect(a.snapshot.phase, ConnectionPhase.limited);
    expect(a.snapshot.reason, ConnectionReason.pathUnverified);
    await a.dispose();
  });
  int now = 0;
  late List<ProbeRequest> requests;
  late List<FakeExchange> exchanges;
  late ProbeAdapter adapter;
  ConnectionProbePolicy policy({
    Set<IpFamily> families = const {IpFamily.ipv4},
    int expiry = 100000,
  }) => ConnectionProbePolicy(
    version: 1,
    egressBaselineVersion: 2,
    egressValidUntilMs: expiry,
    requiredFamilies: families,
    probeTimeoutMs: 100,
  );
  ProbeEgressBaseline baseline() => ProbeEgressBaseline({
    IpFamily.ipv4: {'8.8.8.8'},
    IpFamily.ipv6: {'2606:4700:4700::1111'},
  }, version: 2);
  ProbeAdapter make({
    bool configured = true,
    Set<IpFamily> families = const {IpFamily.ipv4},
    int expiry = 100000,
    FakeExchange Function()? factory,
    int Function()? clock,
  }) => ProbeAdapter(
    clockMilliseconds: clock ?? () => now,
    policy: policy(families: families, expiry: expiry),
    origin: configured ? 'https://probe.example.invalid' : null,
    baseline: baseline(),
    open: (r) {
      requests.add(r);
      final e = factory?.call() ?? FakeExchange();
      exchanges.add(e);
      return e;
    },
  );
  ConnectionSession running({bool tun = true}) {
    final s = adapter.start(context);
    adapter.engineRunning(s);
    if (tun) {
      adapter.tunnelConfirmed(s);
    }
    return s;
  }

  setUp(() {
    now = 0;
    requests = [];
    exchanges = [];
    adapter = make();
  });
  tearDown(() async {
    await adapter.dispose();
  });
  test('未配置不创建请求', () async {
    await adapter.dispose();
    adapter = make(configured: false);
    await adapter.verify(running(), configurationConfirmed: true);
    expect(requests, isEmpty);
    expect(adapter.snapshot.reason, ConnectionReason.probeNotConfigured);
  });
  test('没有独立TUN或者路径确认时零请求', () async {
    var s = running(tun: false);
    await adapter.verify(s, configurationConfirmed: true);
    expect(requests, isEmpty);
    adapter.tunnelConfirmed(s);
    await adapter.verify(s);
    expect(requests, isEmpty);
    expect(adapter.snapshot.reason, ConnectionReason.pathUnverified);
  });
  test('过期白名单零请求，版本不符也零请求', () async {
    await adapter.dispose();
    adapter = make(expiry: 1);
    now = 1;
    await adapter.verify(running(), configurationConfirmed: true);
    expect(requests, isEmpty);
    await adapter.dispose();
    adapter = ProbeAdapter(
      clockMilliseconds: () => now,
      policy: policy(),
      origin: 'https://probe.example.invalid',
      baseline: ProbeEgressBaseline({
        IpFamily.ipv4: {'8.8.8.8'},
      }, version: 9),
      open: (r) {
        fail('不得调用transport');
      },
    );
    await adapter.verify(running(), configurationConfirmed: true);
    expect(adapter.snapshot.phase, isNot(ConnectionPhase.available));
  });
  test('单次有效响应接入模型，但不能签服务端首连', () async {
    final s = running();
    final work = adapter.verify(s, configurationConfirmed: true);
    expect(requests.length, 1);
    exchanges.single.succeed(requests.single);
    await work;
    expect(adapter.snapshot.phase, ConnectionPhase.available);
    expect(adapter.snapshot.serverVerifiedFirstConnection, isFalse);
    expect(exchanges.single.closes, 1);
  });
  test('连续重试仅一个在飞请求', () async {
    final s = running();
    final work = adapter.verify(s, configurationConfirmed: true);
    await adapter.verify(s, configurationConfirmed: true);
    expect(requests.length, 1);
    exchanges.single.succeed(requests.single);
    await work;
  });
  for (final kind in ['tls', 'dns', 'nonce', 'exception']) {
    test('失败$kind不能available且不重试', () async {
      final work = adapter.verify(running(), configurationConfirmed: true);
      if (kind == 'exception') {
        exchanges.single.pending.completeError(Exception('RAW_SECRET'));
      } else {
        exchanges.single.succeed(
          requests.single,
          tls: kind != 'tls',
          dns: kind != 'dns',
          nonce: kind == 'nonce' ? 'x' : null,
        );
      }
      await work;
      expect(adapter.snapshot.phase, ConnectionPhase.limited);
      expect(requests.length, 1);
      expect(exchanges.single.closes, 1);
    });
  }
  for (final event in [
    'disconnect',
    'invalidate',
    'engineFailed',
    'dispose',
    'start',
  ]) {
    test('$event取消且旧成功不得覆盖', () async {
      final s = running();
      final work = adapter.verify(s, configurationConfirmed: true);
      switch (event) {
        case 'disconnect':
          adapter.disconnect();
        case 'invalidate':
          adapter.invalidate(changed);
        case 'engineFailed':
          adapter.engineFailed(s);
        case 'dispose':
          await adapter.dispose();
        case 'start':
          adapter.start(changed);
      }
      exchanges.single.succeed(requests.single);
      await work;
      expect(adapter.snapshot.phase, isNot(ConnectionPhase.available));
      expect(exchanges.single.closes, 1);
    });
  }
  test('双族顺序请求、nonce不同且共享总deadline', () async {
    await adapter.dispose();
    adapter = make(families: {IpFamily.ipv4, IpFamily.ipv6});
    final work = adapter.verify(running(), configurationConfirmed: true);
    final first = requests.single;
    now = 40;
    exchanges.single.succeed(first);
    for (var i = 0; i < 8; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(requests.length, 2);
    expect(requests.last.nonce, isNot(first.nonce));
    expect(requests.last.deadlineMs, first.deadlineMs);
    exchanges.last.succeed(requests.last);
    await work;
    expect(adapter.snapshot.phase, ConnectionPhase.available);
  });
  test('响应挂起到总期限时取消，不保留timer', () async {
    await adapter.dispose();
    final watch = Stopwatch()..start();
    adapter = make(clock: () => watch.elapsedMilliseconds);
    final work = adapter.verify(running(), configurationConfirmed: true);
    await work.timeout(const Duration(seconds: 2));
    expect(adapter.snapshot.reason, ConnectionReason.probeTimeout);
    expect(exchanges.single.closes, 1);
  });
  test('基线先到期时取消，不等到总期限', () async {
    await adapter.dispose();
    final watch = Stopwatch()..start();
    adapter = make(expiry: 40, clock: () => watch.elapsedMilliseconds);
    final work = adapter.verify(running(), configurationConfirmed: true);
    await work.timeout(const Duration(seconds: 2));
    expect(adapter.snapshot.phase, isNot(ConnectionPhase.available));
    expect(exchanges.single.closes, 1);
  });
  test('close未完成不放行新轮次，旧结果也不能变绿', () async {
    final closing = Completer<void>();
    await adapter.dispose();
    adapter = make(factory: () => FakeExchange(closing: closing));
    final work = adapter.verify(running(), configurationConfirmed: true);
    adapter.disconnect();
    final s = running();
    await adapter.verify(s, configurationConfirmed: true);
    expect(requests.length, 1);
    closing.complete();
    await work;
    expect(exchanges.single.closes, 1);
  });
  test('close失败锁闭transport，不把异常原文传播出去', () async {
    await adapter.dispose();
    adapter = make(factory: () => FakeExchange(closeFails: true));
    final s = running();
    final work = adapter.verify(s, configurationConfirmed: true);
    exchanges.single.succeed(requests.single);
    await work;
    expect(adapter.snapshot.phase, isNot(ConnectionPhase.available));
    await adapter.verify(s, configurationConfirmed: true);
    expect(requests.length, 1);
  });
  test('body慢流超时主动取消订阅而不只忽略Future', () async {
    await adapter.dispose();
    final watch = Stopwatch()..start();
    adapter = make(clock: () => watch.elapsedMilliseconds);
    final stream = ProbeBody();
    final work = adapter.verify(running(), configurationConfirmed: true);
    exchanges.single.pending.complete(
      ProbeResponse(
        status: 200,
        headers: {
          'content-type': ['application/json'],
          'cache-control': ['no-store'],
          'cdn-cache-control': ['no-store'],
        },
        body: stream,
        dnsVerified: true,
        pathVerified: true,
        tlsVerified: true,
      ),
    );
    await work.timeout(const Duration(seconds: 2));
    expect(stream.isCancelled, isTrue);
    expect(adapter.snapshot.reason, ConnectionReason.probeTimeout);
    stream.finish();
  });

  test('建票及调度耗时不能延长总deadline', () async {
    await adapter.dispose();
    var tick = 0;
    final reads = <int>[];
    adapter = make(
      clock: () {
        reads.add(tick);
        return tick++;
      },
    );
    final session = running();
    reads.clear();
    final work = adapter.verify(session, configurationConfirmed: true);
    final firstRead = reads.first;
    final sentDeadline = requests.single.deadlineMs;
    adapter.disconnect();
    await work;
    expect(sentDeadline, firstRead + 100);
  });

  test('timer尚未执行也拒绝绝对截止时刻的成功', () async {
    await adapter.dispose();
    var tick = 0;
    int? held;
    adapter = make(clock: () => held ?? tick++);
    final session = running();
    final work = adapter.verify(session, configurationConfirmed: true);
    held = requests.single.deadlineMs;
    exchanges.single.succeed(requests.single);
    await work;
    expect(adapter.snapshot.phase, isNot(ConnectionPhase.available));
  });

  for (final late in [false, true]) {
    for (final finishWithError in [false, true]) {
      test('响应通道在消费前后结束或失败都收口 $late/$finishWithError', () async {
        final body = ProbeBody();
        final session = running();
        final work = adapter.verify(session, configurationConfirmed: true);
        exchanges.single.pending.complete(
          ProbeResponse(
            status: 200,
            headers: {
              'content-type': ['application/json'],
              'cache-control': ['no-store'],
              'cdn-cache-control': ['no-store'],
            },
            body: body,
            dnsVerified: true,
            pathVerified: true,
            tlsVerified: true,
          ),
        );
        if (late) {
          await Future<void>.delayed(Duration.zero);
        }
        if (finishWithError) {
          body.fail();
        } else {
          body.finish();
        }
        await work.timeout(const Duration(seconds: 2));
        expect(adapter.snapshot.phase, ConnectionPhase.limited);
        expect(exchanges.single.closes, 1);
        expect(body.isCancelled, isTrue);
      });
    }
  }
  test('body结束后资源close挂起仍不放行，抛错后永久锁闭', () async {
    await adapter.dispose();
    final gate = Completer<void>();
    adapter = make(
      factory: () => FakeExchange(closing: gate, closeFailsAfterWait: true),
    );
    final session = running();
    final work = adapter.verify(session, configurationConfirmed: true);
    exchanges.single.succeed(requests.single);
    for (var i = 0; i < 4; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    await adapter.verify(session, configurationConfirmed: true);
    expect(requests.length, 1);
    gate.complete();
    await work;
    await adapter.verify(session, configurationConfirmed: true);
    expect(requests.length, 1);
    expect(adapter.snapshot.phase, isNot(ConnectionPhase.available));
  });

  test('dispose后永不新建请求', () async {
    final s = running();
    await adapter.dispose();
    await adapter.verify(s, configurationConfirmed: true);
    expect(requests, isEmpty);
  });
}
