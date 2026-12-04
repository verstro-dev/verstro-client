import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const context = ConnectionContext(
    configurationRevision: 1,
    networkEpoch: 1,
    accountEpoch: 1,
  );

  test('未确认隧道时不能作为领取首连挑战的条件', () {
    final truth = ConnectionTruth(clockMilliseconds: () => 1000);
    expect(truth.snapshot.tunnelConfirmed, isFalse);
    final session = truth.start(context);
    truth.engineRunning(session);
    expect(truth.snapshot.tunnelConfirmed, isFalse);
    expect(truth.snapshot.reason, ConnectionReason.tunnelUnconfirmed);
  });

  test('隧道确认后探针未配置仍保留本机隧道标记', () {
    final truth = ConnectionTruth(clockMilliseconds: () => 1000);
    final session = truth.start(context);
    truth.engineRunning(session);
    expect(truth.tunnelConfirmed(session), isTrue);
    expect(truth.snapshot.phase, ConnectionPhase.tunnelStarted);
    expect(truth.snapshot.tunnelConfirmed, isTrue);
    expect(truth.beginProbe(session), isNull);
    expect(truth.snapshot.phase, ConnectionPhase.limited);
    expect(truth.snapshot.reason, ConnectionReason.probeNotConfigured);
    expect(truth.snapshot.tunnelConfirmed, isTrue);
    truth.tunnelUnconfirmed(session);
    expect(truth.snapshot.tunnelConfirmed, isFalse);
  });
}
