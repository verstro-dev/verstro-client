import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var now = 0;
  const context = ConnectionContext(
    configurationRevision: 1,
    networkEpoch: 1,
    accountEpoch: 1,
  );
  late ConnectionTruth model;
  ConnectionProbePolicy policy({Set<IpFamily>? families}) =>
      ConnectionProbePolicy(
        version: 1,
        egressBaselineVersion: 2,
        egressValidUntilMs: 1000000,
        requiredFamilies: families ?? {IpFamily.ipv4},
      );
  ProbeEvidence passed({int policyVersion = 1, int baselineVersion = 2}) =>
      ProbeEvidence(
        policyVersion: policyVersion,
        egressBaselineVersion: baselineVersion,
        dns: ProbeCheck.passed,
        tls: ProbeCheck.passed,
        payload: ProbeCheck.passed,
        nonce: ProbeCheck.passed,
        path: ProbeCheck.passed,
        egress: ProbeCheck.passed,
        families: {IpFamily.ipv4: ProbeCheck.passed},
      );
  ConnectionSession running() {
    final session = model.start(context);
    model.engineRunning(session);
    model.tunnelConfirmed(session);
    return session;
  }

  setUp(() {
    now = 0;
    model = ConnectionTruth(clockMilliseconds: () => now, policy: policy());
  });

  test('核心运行不能证明TUN已建立', () {
    expect(model.snapshot.phase, ConnectionPhase.disconnected);
    final session = model.start(context);
    expect(model.snapshot.phase, ConnectionPhase.starting);
    model.engineRunning(session);
    expect(model.snapshot.phase, ConnectionPhase.limited);
    expect(model.snapshot.reason, ConnectionReason.tunnelUnconfirmed);
    expect(model.beginProbe(session), isNull);
    model.tunnelConfirmed(session);
    expect(model.snapshot.phase, ConnectionPhase.tunnelStarted);
  });

  test('未报告核心运行时的TUN通知不能单独点亮', () {
    final session = model.start(context);
    expect(model.tunnelConfirmed(session), isFalse);
    expect(model.snapshot.phase, ConnectionPhase.starting);
  });

  test('完整当前轮次只产生有限期本地路径结论', () {
    final ticket = model.beginProbe(running())!;
    expect(model.snapshot.phase, ConnectionPhase.verifying);
    expect(model.completeProbe(ticket, passed()), isTrue);
    expect(model.snapshot.phase, ConnectionPhase.available);
    expect(model.snapshot.evidenceExpiresAtMs, 60000);
    expect(model.snapshot.serverVerifiedFirstConnection, isFalse);
  });

  test('无真实policy不默认访问或声明可用', () {
    model = ConnectionTruth(clockMilliseconds: () => now);
    expect(model.beginProbe(running()), isNull);
    expect(model.snapshot.reason, ConnectionReason.probeNotConfigured);
  });

  for (final missing in ['dns', 'tls', 'payload', 'nonce', 'path', 'egress']) {
    for (final result in [ProbeCheck.unknown, ProbeCheck.failed]) {
      test('$missing=$result不能被其它成功覆盖', () {
        final ticket = model.beginProbe(running())!;
        final evidence = ProbeEvidence(
          policyVersion: 1,
          egressBaselineVersion: 2,
          dns: missing == 'dns' ? result : ProbeCheck.passed,
          tls: missing == 'tls' ? result : ProbeCheck.passed,
          payload: missing == 'payload' ? result : ProbeCheck.passed,
          nonce: missing == 'nonce' ? result : ProbeCheck.passed,
          path: missing == 'path' ? result : ProbeCheck.passed,
          egress: missing == 'egress' ? result : ProbeCheck.passed,
          families: {IpFamily.ipv4: ProbeCheck.passed},
        );
        model.completeProbe(ticket, evidence);
        expect(model.snapshot.phase, ConnectionPhase.limited);
        expect(model.snapshot.evidenceExpiresAtMs, isNull);
      });
    }
  }

  test('仅IPv4成功不能满足同时声明的IPv6', () {
    model = ConnectionTruth(
      clockMilliseconds: () => now,
      policy: policy(families: {IpFamily.ipv4, IpFamily.ipv6}),
    );
    model.completeProbe(model.beginProbe(running())!, passed());
    expect(model.snapshot.reason, ConnectionReason.addressFamilyUnverified);
  });

  test('证据policy及出口基线版本必须匹配', () {
    final session = running();
    model.completeProbe(model.beginProbe(session)!, passed(policyVersion: 2));
    expect(model.snapshot.reason, ConnectionReason.policyMismatch);
    model.completeProbe(model.beginProbe(session)!, passed(baselineVersion: 3));
    expect(model.snapshot.reason, ConnectionReason.policyMismatch);
  });

  test('读取时强制TTL到期，不依赖UI计时器', () {
    model.completeProbe(model.beginProbe(running())!, passed());
    now = 59999;
    expect(model.snapshot.phase, ConnectionPhase.available);
    now = 60000;
    expect(model.snapshot.reason, ConnectionReason.evidenceExpired);
  });

  test('出口基线到期先于证据TTL也不能保留绿灯', () {
    model = ConnectionTruth(
      clockMilliseconds: () => now,
      policy: ConnectionProbePolicy(
        version: 1,
        egressBaselineVersion: 2,
        egressValidUntilMs: 20,
        requiredFamilies: {IpFamily.ipv4},
      ),
    );
    final session = running();
    model.completeProbe(model.beginProbe(session)!, passed());
    now = 20;
    expect(model.snapshot.reason, ConnectionReason.egressBaselineExpired);
    expect(model.beginProbe(session), isNull);
  });

  test('同一时刻的新启动也拒绝旧session和旧ticket', () {
    final oldSession = running();
    final oldTicket = model.beginProbe(oldSession)!;
    final newSession = model.start(context);
    expect(model.engineRunning(oldSession), isFalse);
    expect(model.completeProbe(oldTicket, passed()), isFalse);
    expect(model.snapshot.phase, ConnectionPhase.starting);
    expect(model.engineRunning(newSession), isTrue);
  });

  test('断开之后迟到成功不复活连接', () {
    final session = running();
    final ticket = model.beginProbe(session)!;
    model.disconnect();
    expect(model.completeProbe(ticket, passed()), isFalse);
    expect(model.engineRunning(session), isFalse);
    expect(model.tunnelConfirmed(session), isFalse);
    expect(model.snapshot.phase, ConnectionPhase.disconnected);
  });

  test('重复重试最多一个在飞ticket且旧轮次不可重放', () {
    final session = running();
    final first = model.beginProbe(session)!;
    expect(model.beginProbe(session), isNull);
    model.completeProbe(first, passed());
    final second = model.beginProbe(session)!;
    expect(model.completeProbe(first, passed()), isFalse);
    expect(model.snapshot.phase, ConnectionPhase.verifying);
    expect(model.completeProbe(second, passed()), isTrue);
  });

  test('探针deadline精确到期且迟到完成被拒绝', () {
    final ticket = model.beginProbe(running())!;
    now = 10000;
    expect(model.completeProbe(ticket, passed()), isFalse);
    expect(model.snapshot.reason, ConnectionReason.probeTimeout);
  });

  test('启动deadline后旧核心通知不自动恢复', () {
    final session = model.start(context);
    now = 30000;
    expect(model.snapshot.phase, ConnectionPhase.failed);
    expect(model.snapshot.reason, ConnectionReason.startTimeout);
    expect(model.engineRunning(session), isFalse);
  });

  test('明确核心失败优先清理在飞结果', () {
    final session = running();
    final ticket = model.beginProbe(session)!;
    model.engineFailed(session);
    expect(model.snapshot.reason, ConnectionReason.engineFailed);
    expect(model.completeProbe(ticket, passed()), isFalse);
  });

  test('重复平台通知不重置正在验证的轮次或成功TTL', () {
    final session = running();
    final ticket = model.beginProbe(session)!;
    model.engineRunning(session);
    model.tunnelConfirmed(session);
    expect(model.snapshot.phase, ConnectionPhase.verifying);
    model.completeProbe(ticket, passed());
    now = 100;
    model.engineRunning(session);
    model.tunnelConfirmed(session);
    expect(model.snapshot.evidenceExpiresAtMs, 60000);
  });

  for (final changed in [
    const ConnectionContext(
      configurationRevision: 2,
      networkEpoch: 1,
      accountEpoch: 1,
    ),
    const ConnectionContext(
      configurationRevision: 1,
      networkEpoch: 2,
      accountEpoch: 1,
    ),
  ]) {
    test(
      '配置或网络改变要求新的TUN确认和轮次：${changed.configurationRevision}/${changed.networkEpoch}',
      () {
        final ticket = model.beginProbe(running())!;
        final session = model.invalidate(changed);
        expect(model.completeProbe(ticket, passed()), isFalse);
        expect(model.snapshot.reason, ConnectionReason.tunnelUnconfirmed);
        expect(model.beginProbe(session), isNull);
        model.tunnelConfirmed(session);
        expect(model.beginProbe(session), isNotNull);
      },
    );
  }

  test('换账户不可继承核心或首连状态', () {
    final ticket = model.beginProbe(running())!;
    model.invalidate(
      const ConnectionContext(
        configurationRevision: 1,
        networkEpoch: 1,
        accountEpoch: 2,
      ),
    );
    expect(model.completeProbe(ticket, passed()), isFalse);
    expect(model.snapshot.phase, ConnectionPhase.disconnected);
    expect(model.snapshot.serverVerifiedFirstConnection, isFalse);
  });

  test('单调时钟倒退失效所有旧凭证', () {
    now = 10;
    final session = running();
    final ticket = model.beginProbe(session)!;
    now = 9;
    expect(model.snapshot.reason, ConnectionReason.clockDiscontinuity);
    expect(model.completeProbe(ticket, passed()), isFalse);
    expect(model.tunnelConfirmed(session), isFalse);
  });

  test('时钟倒退后重新start也不能复活已过期policy', () {
    model = ConnectionTruth(
      clockMilliseconds: () => now,
      policy: ConnectionProbePolicy(
        version: 1,
        egressBaselineVersion: 2,
        egressValidUntilMs: 100,
        requiredFamilies: {IpFamily.ipv4},
      ),
    );
    model.completeProbe(model.beginProbe(running())!, passed());
    now = 100;
    expect(model.snapshot.reason, ConnectionReason.egressBaselineExpired);
    now = 0;
    expect(model.snapshot.reason, ConnectionReason.clockDiscontinuity);
    final session = running();
    expect(model.beginProbe(session), isNull);
    expect(model.snapshot.reason, ConnectionReason.clockDiscontinuity);
    final invalidated = model.invalidate(context);
    model.tunnelConfirmed(invalidated);
    expect(model.beginProbe(invalidated), isNull);
  });

  for (final changed in [
    const ConnectionContext(
      configurationRevision: 2,
      networkEpoch: 1,
      accountEpoch: 1,
    ),
    const ConnectionContext(
      configurationRevision: 1,
      networkEpoch: 2,
      accountEpoch: 1,
    ),
  ]) {
    test(
      '启动中配置/网络失效仍接受新session：${changed.configurationRevision}/${changed.networkEpoch}',
      () {
        final old = model.start(context);
        now = 1000;
        final fresh = model.invalidate(changed);
        expect(model.snapshot.phase, ConnectionPhase.starting);
        expect(model.engineRunning(old), isFalse);
        expect(model.engineRunning(fresh), isTrue);
        expect(model.tunnelConfirmed(fresh), isTrue);
        expect(model.beginProbe(fresh), isNotNull);
      },
    );
  }

  test('启动中失效不能重置或丢弃剩余启动期限', () {
    model.start(context);
    now = 20000;
    final fresh = model.invalidate(context);
    now = 29999;
    expect(model.snapshot.phase, ConnectionPhase.starting);
    now = 30000;
    expect(model.snapshot.reason, ConnectionReason.startTimeout);
    expect(model.engineRunning(fresh), isFalse);
  });

  test('启动中切换账户仍必须断开', () {
    model.start(context);
    final fresh = model.invalidate(
      const ConnectionContext(
        configurationRevision: 1,
        networkEpoch: 1,
        accountEpoch: 2,
      ),
    );
    expect(model.snapshot.phase, ConnectionPhase.disconnected);
    expect(model.engineRunning(fresh), isFalse);
  });

  test('另一个模型的session不能复用', () {
    final other = ConnectionTruth(
      clockMilliseconds: () => now,
      policy: policy(),
    );
    final foreign = other.start(context);
    model.start(context);
    expect(model.engineRunning(foreign), isFalse);
  });

  test('policy的IP族不可被调用方事后改变且空集合拒绝', () {
    final families = {IpFamily.ipv4};
    final frozen = policy(families: families);
    families.add(IpFamily.ipv6);
    expect(frozen.requiredFamilies, {IpFamily.ipv4});
    expect(() => policy(families: {}), throwsArgumentError);
  });
}
