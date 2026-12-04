import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/verstro/connection/connection_monitor_binding.dart';
import 'package:fl_clash/verstro/connection/connection_monitor_provider.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/tun_runtime_source.dart';

void main() {
  testWidgets('隐藏检测widget仍观测；后台停读、恢复重读、移除停止timer', (tester) async {
    var reads = 0;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final container = ProviderContainer(
      overrides: [
        isStartProvider.overrideWith((ref) => true),
        tunRuntimeReaderProvider.overrideWithValue(() async {
          reads++;
          return TunRuntimeSnapshot.parse({
            'schema': 'verstro.tun-runtime/v1',
            'instance': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
            'revision': '1',
            'supported': true,
            'engine_running': true,
            'tun_created': true,
            'interface_up': true,
          });
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ConnectionMonitorBinding(child: SizedBox()),
      ),
    );
    await tester.pump();
    expect(reads, 1);
    expect(
      container.read(connectionMonitorProvider).snapshot.reason,
      ConnectionReason.probeNotConfigured,
    );
    await tester.pump(const Duration(seconds: 5));
    expect(reads, 2);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 10));
    expect(reads, 2);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(reads, 3);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    expect(reads, 3);
    expect(
      container.read(connectionMonitorProvider).snapshot.phase,
      ConnectionPhase.disconnected,
    );
  });
  testWidgets('账户撤销后的旧计时不能重新授权start', (tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    var reads = 0;
    final container = ProviderContainer(
      overrides: [
        tunRuntimeReaderProvider.overrideWithValue(() async {
          reads++;
          return null;
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ConnectionMonitorBinding(child: SizedBox()),
      ),
    );
    final m = container.read(connectionMonitorProvider.notifier).monitor;
    m.accountChanged();
    container.read(runTimeProvider.notifier).value = 42;
    await tester.pump();
    expect(m.isRequested, false);
    expect(reads, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
