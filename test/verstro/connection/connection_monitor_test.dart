import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/connection/connection_monitor.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/tun_runtime_source.dart';

TunRuntimeSnapshot sample({
  String revision = '1',
  bool up = true,
  bool running = true,
}) => TunRuntimeSnapshot.parse({
  'schema': 'verstro.tun-runtime/v1',
  'instance': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  'revision': revision,
  'supported': true,
  'engine_running': running,
  'tun_created': running,
  'interface_up': running && up,
})!;
void main() {
  test('启动意图不是事实，读取后仍只能未配置，永不available', () async {
    final m = ConnectionMonitor(clock: () => 100, read: () async => sample());
    addTearDown(m.dispose);
    m.start();
    expect(m.snapshot.phase, ConnectionPhase.starting);
    await m.refresh();
    expect(m.snapshot.phase, ConnectionPhase.limited);
    expect(m.snapshot.reason, ConnectionReason.probeNotConfigured);
    expect(m.snapshot.serverVerifiedFirstConnection, false);
  });
  test('停止先撤事实，迟到成功不恢复', () async {
    final p = Completer<TunRuntimeSnapshot?>();
    final m = ConnectionMonitor(clock: () => 100, read: () => p.future);
    addTearDown(m.dispose);
    m.start();
    final r = m.refresh();
    m.stop();
    p.complete(sample());
    await r;
    expect(m.snapshot.phase, ConnectionPhase.disconnected);
  });
  test('账户改变即断开，旧来源不能写入新账户', () async {
    final p = Completer<TunRuntimeSnapshot?>();
    final m = ConnectionMonitor(clock: () => 100, read: () => p.future);
    addTearDown(m.dispose);
    m.start();
    final r = m.refresh();
    m.accountChanged();
    p.complete(sample());
    await r;
    expect(m.snapshot.phase, ConnectionPhase.disconnected);
  });
  test('后台撤证据且不读，恢复产生新session', () async {
    var reads = 0;
    final m = ConnectionMonitor(
      clock: () => 100,
      read: () async {
        reads++;
        return sample();
      },
    );
    addTearDown(m.dispose);
    m.start();
    await m.refresh();
    final generation = m.snapshot.generation;
    m.setForeground(false);
    await m.refresh();
    expect(reads, 1);
    expect(m.snapshot.reason, ConnectionReason.tunnelUnconfirmed);
    m.setForeground(true);
    await m.refresh();
    expect(m.snapshot.generation, greaterThan(generation));
    expect(reads, 2);
  });
  test('配置操作期间不查询，结束后新代读取', () async {
    var reads = 0;
    final m = ConnectionMonitor(
      clock: () => 100,
      read: () async {
        reads++;
        return sample();
      },
    );
    addTearDown(m.dispose);
    m.start();
    await m.refresh();
    m.beginMutation();
    await m.refresh();
    expect(reads, 1);
    m.endMutation();
    await m.refresh();
    expect(reads, 2);
  });
  test('并发刷新单在飞，dispose后迟到不通知', () async {
    var reads = 0, notices = 0;
    final p = Completer<TunRuntimeSnapshot?>();
    final m = ConnectionMonitor(
      clock: () => 100,
      read: () {
        reads++;
        return p.future;
      },
      onChanged: () {
        notices++;
      },
    );
    m.start();
    final r = m.refresh();
    await m.refresh();
    expect(reads, 1);
    m.dispose();
    final n = notices;
    p.complete(sample());
    await r;
    expect(notices, n);
  });
  test('源revision变化先换新session再读取，不能沿旧代确认', () async {
    var revision = '1';
    final m = ConnectionMonitor(
      clock: () => 100,
      read: () async => sample(revision: revision),
    );
    addTearDown(m.dispose);
    m.start();
    await m.refresh();
    final g = m.snapshot.generation;
    revision = '2';
    await m.refresh();
    expect(m.snapshot.generation, greaterThan(g));
    expect(m.snapshot.reason, ConnectionReason.tunnelUnconfirmed);
    await m.refresh();
    expect(m.snapshot.reason, ConnectionReason.probeNotConfigured);
  });
  test('明确核心不运行不伪称隧道，未知来源不确认', () async {
    final m = ConnectionMonitor(
      clock: () => 100,
      read: () async => sample(running: false),
    );
    addTearDown(m.dispose);
    m.start();
    await m.refresh();
    expect(m.snapshot.phase, ConnectionPhase.failed);
  });
  test('启动操作超过30秒仍能在操作结束后观察实际TUN', () async {
    var now = 0, reads = 0;
    final m = ConnectionMonitor(
      clock: () => now,
      read: () async {
        reads++;
        return sample();
      },
    );
    addTearDown(m.dispose);
    m.start();
    m.beginMutation();
    now = 31001;
    m.endMutation();
    await m.refresh();
    expect(reads, 1);
    expect(m.snapshot.reason, ConnectionReason.probeNotConfigured);
  });
  test('核心曾未运行不锁死后续合法只读观察', () async {
    var running = false, reads = 0;
    final m = ConnectionMonitor(
      clock: () => 100,
      read: () async {
        reads++;
        return sample(running: running);
      },
    );
    addTearDown(m.dispose);
    m.start();
    await m.refresh();
    running = true;
    await m.refresh();
    expect(reads, 2);
    expect(m.snapshot.reason, ConnectionReason.probeNotConfigured);
  });
  test('停用或换账户使启动continuation永久失效，新意图不能救活旧token', () async {
    final m = ConnectionMonitor(clock: () => 100, read: () async => sample());
    addTearDown(m.dispose);
    final old = m.start();
    expect(m.isCurrent(old), true);
    m.stop();
    expect(m.isCurrent(old), false);
    final next = m.start();
    expect(m.isCurrent(next), true);
    expect(m.isCurrent(old), false);
    m.accountChanged();
    expect(m.isCurrent(next), false);
  });
}
