import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/probe_protocol.dart';
import 'package:fl_clash/verstro/connection/owned_probe_source.dart';
import 'package:fl_clash/verstro/connection/tun_runtime_source.dart';

void main() {
  final runtime = TunRuntimeSnapshot.parse({
    'schema': 'verstro.tun-runtime/v1',
    'instance': '0123456789abcdef0123456789abcdef',
    'revision': '4',
    'supported': true,
    'engine_running': true,
    'tun_created': true,
    'interface_up': true,
  })!;
  ProbeRequest request() {
    final t = ConnectionTruth(
      clockMilliseconds: () => 1,
      policy: ConnectionProbePolicy(
        version: 1,
        egressBaselineVersion: 1,
        egressValidUntilMs: 10001,
        requiredFamilies: {IpFamily.ipv4},
      ),
    );
    final s = t.start(
      const ConnectionContext(
        configurationRevision: 2,
        networkEpoch: 3,
        accountEpoch: 4,
      ),
    );
    t.engineRunning(s);
    t.tunnelConfirmed(s);
    return ProbeRequest(
      origin: 'https://connectivity.verstro.com',
      nonce: ProbeRequest.newNonce(),
      family: IpFamily.ipv4,
      deadlineMs: 10001,
      dnsDeadlineMs: 3001,
      ticket: t.beginProbe(s),
    );
  }

  test('真实socket端点与完整代际绑定，只返回固定分类', () async {
    final calls = <Map<String, Object?>>[];
    final source = CoreOwnedProbeSource(
      runtime: runtime,
      leaf: 'node',
      clock: () => 1,
      isCurrent: (_) => true,
      invoke: (m) async {
        calls.add(m);
        return {
          'schema': 'verstro.owned-probe/v1',
          'verdict': switch (m['op']) {
            'begin' => 'configured',
            'bind' => 'bound',
            'read' => 'matched',
            _ => 'released',
          },
        };
      },
    );
    final lease = source.open(request())!;
    expect(await lease.prepare(), true);
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final peer = server.first;
    final socket = await RawSocket.connect(
      InternetAddress.loopbackIPv4,
      server.port,
    );
    final accepted = await peer;
    expect(await lease.bind(socket), true);
    expect(await lease.confirm(), true);
    expect(calls[1]['source'], '${socket.address.address}:${socket.port}');
    expect(
      calls[1]['destination'],
      '${socket.remoteAddress.address}:${socket.remotePort}',
    );
    expect(calls[0]['scope'], '1:2:3:4:1');
    expect(calls[0]['revision'], '4');
    await lease.close();
    await socket.close();
    await accepted.close();
    await server.close();
    expect(calls.last['op'], 'release');
  });
  test('迟到begin必须释放且收口前不开放新轮', () async {
    final begin = Completer<Object?>();
    var current = true;
    final calls = <String>[];
    final source = CoreOwnedProbeSource(
      runtime: runtime,
      leaf: 'node',
      clock: () => 1,
      isCurrent: (_) => current,
      invoke: (m) {
        calls.add(m['op'] as String);
        return m['op'] == 'begin'
            ? begin.future
            : Future.value({
                'schema': 'verstro.owned-probe/v1',
                'verdict': 'released',
              });
      },
    );
    final lease = source.open(request())!;
    final preparing = lease.prepare();
    current = false;
    final closing = lease.close();
    expect(source.open(request()), null);
    begin.complete({
      'schema': 'verstro.owned-probe/v1',
      'verdict': 'configured',
    });
    expect(await preparing, false);
    await closing;
    expect(calls, ['begin', 'release']);
  });
  test('release无法证实收口必须报错并锁闭来源', () async {
    final source = CoreOwnedProbeSource(
      runtime: runtime,
      leaf: 'node',
      clock: () => 1,
      isCurrent: (_) => true,
      invoke: (m) async => {
        'schema': 'verstro.owned-probe/v1',
        'verdict': m['op'] == 'begin' ? 'configured' : 'unknown',
      },
    );
    final l = source.open(request())!;
    expect(await l.prepare(), true);
    await expectLater(l.close(), throwsStateError);
    expect(source.open(request()), isNull);
  });
  test('坏schema或无真实来源不能通过', () async {
    final source = CoreOwnedProbeSource(
      runtime: runtime,
      leaf: 'node',
      clock: () => 1,
      isCurrent: (_) => true,
      invoke: (_) async => {'schema': 'wrong', 'verdict': 'matched'},
    );
    final l = source.open(request())!;
    expect(await l.prepare(), false);
    expect(await l.confirm(), false);
    await expectLater(l.close(), throwsStateError);
  });
}
