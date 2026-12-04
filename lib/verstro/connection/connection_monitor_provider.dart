import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/providers/providers.dart';
import 'connection_monitor.dart';
import 'connection_truth.dart';
import 'tun_runtime_source.dart';

final tunRuntimeReaderProvider =
    Provider<Future<TunRuntimeSnapshot?> Function()>(
      (ref) => ref.read(coreHandlerProvider).getTunRuntimeState,
    );

class ConnectionMonitorView {
  const ConnectionMonitorView(this.snapshot, this.foreground);
  final ConnectionSnapshot snapshot;
  final bool foreground;
}

final connectionMonitorProvider =
    NotifierProvider<ConnectionMonitorNotifier, ConnectionMonitorView>(
      ConnectionMonitorNotifier.new,
    );

class ConnectionMonitorNotifier extends Notifier<ConnectionMonitorView> {
  late ConnectionMonitor monitor;
  @override
  ConnectionMonitorView build() {
    final clock = Stopwatch()..start();
    var notificationPending = false;
    monitor = ConnectionMonitor(
      clock: () => clock.elapsedMilliseconds,
      read: ref.read(tunRuntimeReaderProvider),
      onChanged: () {
        // 内存证据已同步撤销；UI通知放到当前构建结束，合并同一事件循环的更新。
        if (notificationPending) return;
        notificationPending = true;
        scheduleMicrotask(() {
          notificationPending = false;
          if (ref.mounted) {
            state = ConnectionMonitorView(
              monitor.snapshot,
              monitor.isForeground,
            );
          }
        });
      },
    );
    ref.onDispose(() {
      monitor.dispose();
      clock.stop();
    });
    return ConnectionMonitorView(monitor.snapshot, monitor.isForeground);
  }
}
