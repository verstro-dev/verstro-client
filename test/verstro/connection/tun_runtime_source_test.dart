import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/probe_adapter.dart';
import 'package:fl_clash/verstro/connection/probe_protocol.dart';
import 'package:fl_clash/verstro/connection/tun_runtime_source.dart';

Map<String, Object> wire({
  String instance = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  String revision = '1',
  bool up = true,
}) => {
  'schema': 'verstro.tun-runtime/v1',
  'instance': instance,
  'revision': revision,
  'supported': true,
  'engine_running': true,
  'tun_created': true,
  'interface_up': up,
};
const context = ConnectionContext(
  configurationRevision: 1,
  networkEpoch: 1,
  accountEpoch: 1,
);

class PendingProbe implements ProbeExchange {
  final body = ProbeBody();
  int closes = 0;
  @override
  Future<ProbeResponse> get response async => ProbeResponse(
    status: 200,
    headers: {
      'content-type': ['application/json'],
      'cache-control': ['no-store'],
      'cdn-cache-control': ['no-store'],
    },
    body: body,
    dnsVerified: true,
    tlsVerified: true,
  );
  @override
  Future<void> close() async {
    closes++;
    body.fail();
  }
}

void main() {
  test('固定schema、字符串revision及来源不矛盾才能确认', () {
    final s = TunRuntimeSnapshot.parse(wire())!;
    expect(s.confirmed, isTrue);
    expect(s.revision, '1');
    expect(TunRuntimeSnapshot.parse(wire(up: false))!.confirmed, isFalse);
    expect(
      TunRuntimeSnapshot.parse({
        ...wire(),
        'tun_created': false,
        'interface_up': false,
      })!.confirmed,
      isFalse,
    );
  });
  final invalid = <Object?>[
    null,
    true,
    '{}',
    {},
    {...wire(), 'extra': 'SECRET'},
    {...wire(), 'schema': 'v2'},
    {...wire(), 'instance': 'device-id'},
    {...wire(), 'revision': 1},
    {...wire(), 'revision': '01'},
    {...wire(), 'revision': '-1'},
    {...wire(), 'revision': '18446744073709551616'},
    {...wire(), 'supported': 'true'},
    {...wire(), 'supported': false},
    {...wire(), 'engine_running': false},
    {...wire(), 'tun_created': false},
    {...wire(), 'revision': '0'},
  ];
  for (var i = 0; i < invalid.length; i++) {
    test('坏包/矛盾来源$i失败关闭', () {
      expect(TunRuntimeSnapshot.parse(invalid[i]), isNull);
    });
  }
  ProbeAdapter make({PendingProbe? probe}) => ProbeAdapter(
    clockMilliseconds: () => 100,
    policy: ConnectionProbePolicy(
      version: 1,
      egressBaselineVersion: 1,
      egressValidUntilMs: 10000,
      requiredFamilies: {IpFamily.ipv4},
    ),
    origin: 'https://probe.test',
    baseline: ProbeEgressBaseline({
      IpFamily.ipv4: {'203.0.113.1'},
    }, version: 1),
    open: probe == null ? null : (_) => probe,
  );
  test('源只确认当前会话TUN，不验证路径/首连', () async {
    final a = make();
    final session = a.start(context);
    a.engineRunning(session);
    final source = TunRuntimeSource(
      adapter: a,
      read: () async => TunRuntimeSnapshot.parse(wire()),
    );
    expect(await source.refresh(session), isTrue);
    expect(a.snapshot.phase, ConnectionPhase.tunnelStarted);
    expect(a.snapshot.serverVerifiedFirstConnection, isFalse);
    source.dispose();
    expect(a.snapshot.phase, ConnectionPhase.limited);
  });
  test('读源失败先撤销旧确认，不能沿用tunnelStarted', () async {
    final a = make();
    final s = a.start(context);
    a.engineRunning(s);
    a.tunnelConfirmed(s);
    final source = TunRuntimeSource(
      adapter: a,
      read: () async => throw StateError('SECRET'),
    );
    final reading = source.refresh(s);
    expect(a.snapshot.phase, ConnectionPhase.limited);
    expect(await reading, isFalse);
  });
  test('旧会话迟到不覆盖新代', () async {
    final pending = Completer<TunRuntimeSnapshot?>();
    final a = make();
    final old = a.start(context);
    a.engineRunning(old);
    final source = TunRuntimeSource(adapter: a, read: () => pending.future);
    final reading = source.refresh(old);
    final current = a.invalidate(context);
    a.engineRunning(current);
    pending.complete(TunRuntimeSnapshot.parse(wire()));
    expect(await reading, isFalse);
    expect(a.snapshot.phase, ConnectionPhase.limited);
  });
  for (final changeInstance in [false, true]) {
    test(
      '${changeInstance ? "实例" : "revision"}变化锁闭同session，新session才可重绑',
      () async {
        var value = wire();
        final a = make();
        final s = a.start(context);
        a.engineRunning(s);
        final source = TunRuntimeSource(
          adapter: a,
          read: () async => TunRuntimeSnapshot.parse(value),
        );
        expect(await source.refresh(s), isTrue);
        value = changeInstance
            ? wire(instance: 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb')
            : wire(revision: '2');
        expect(await source.refresh(s), isFalse);
        expect(a.snapshot.phase, ConnectionPhase.limited);
        value = wire();
        expect(await source.refresh(s), isFalse);
        final next = a.invalidate(context);
        a.engineRunning(next);
        expect(await source.refresh(next), isTrue);
      },
    );
  }
  test('源超时后不重复排队，迟到值不会确认', () async {
    final pending = Completer<TunRuntimeSnapshot?>();
    var calls = 0;
    final a = make();
    final s = a.start(context);
    a.engineRunning(s);
    final source = TunRuntimeSource(
      adapter: a,
      read: () {
        calls++;
        return pending.future;
      },
      timeout: const Duration(milliseconds: 20),
    );
    expect(await source.refresh(s), isFalse);
    expect(await source.refresh(s), isFalse);
    expect(calls, 1);
    pending.complete(TunRuntimeSnapshot.parse(wire()));
    await Future<void>.delayed(Duration.zero);
    expect(a.snapshot.phase, ConnectionPhase.limited);
  });
  test('源dispose使迟到回复无效，不停止VPN', () async {
    final pending = Completer<TunRuntimeSnapshot?>();
    final a = make();
    final s = a.start(context);
    a.engineRunning(s);
    final source = TunRuntimeSource(adapter: a, read: () => pending.future);
    final reading = source.refresh(s);
    source.dispose();
    pending.complete(TunRuntimeSnapshot.parse(wire()));
    expect(await reading, isFalse);
    expect(a.snapshot.phase, ConnectionPhase.limited);
  });
  test('撤销TUN取消正在等待body的探针', () async {
    final probe = PendingProbe();
    final a = make(probe: probe);
    final s = a.start(context);
    a.engineRunning(s);
    a.tunnelConfirmed(s);
    final verifying = a.verify(s, configurationConfirmed: true);
    await Future<void>.delayed(Duration.zero);
    final source = TunRuntimeSource(adapter: a, read: () async => null);
    expect(await source.refresh(s), isFalse);
    await verifying;
    expect(probe.closes, 1);
    expect(a.snapshot.phase, ConnectionPhase.limited);
    expect(a.snapshot.reason, ConnectionReason.tunnelUnconfirmed);
  });
  test('旧session撤销请求不干扰新session', () async {
    var calls = 0;
    final a = make();
    final old = a.start(context);
    final s = a.start(context);
    a.engineRunning(s);
    a.tunnelConfirmed(s);
    final source = TunRuntimeSource(
      adapter: a,
      read: () async {
        calls++;
        return null;
      },
    );
    expect(await source.refresh(old), isFalse);
    expect(calls, 0);
    expect(a.snapshot.phase, ConnectionPhase.tunnelStarted);
  });
}
