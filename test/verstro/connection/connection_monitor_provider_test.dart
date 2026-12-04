import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/verstro/connection/connection_monitor_provider.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/tun_runtime_source.dart';

void main() {
  test('应用级provider复用monitor，停止立即通知且无真实核心', () async {
    var reads = 0;
    final container = ProviderContainer(
      overrides: [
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
    final monitor = container.read(connectionMonitorProvider.notifier).monitor;
    expect(
      identical(
        monitor,
        container.read(connectionMonitorProvider.notifier).monitor,
      ),
      true,
    );
    monitor.start();
    await monitor.refresh();
    await container.pump();
    expect(
      container.read(connectionMonitorProvider).snapshot.reason,
      ConnectionReason.probeNotConfigured,
    );
    monitor.setForeground(false);
    await monitor.refresh();
    await container.pump();
    expect(reads, 1);
    monitor.stop();
    expect(monitor.snapshot.phase, ConnectionPhase.disconnected);
    await Future<void>.value();
    expect(
      container.read(connectionMonitorProvider).snapshot.phase,
      ConnectionPhase.disconnected,
    );
  });
}
