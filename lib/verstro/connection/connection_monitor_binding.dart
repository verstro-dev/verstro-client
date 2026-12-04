import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/providers/state.dart';
import 'connection_monitor.dart';
import 'connection_monitor_provider.dart';

/// 由macOS Application挂载，与是否显示IP检测widget无关；只读本地RPC。
class ConnectionMonitorBinding extends ConsumerStatefulWidget {
  const ConnectionMonitorBinding({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<ConnectionMonitorBinding> createState() => _BindingState();
}

class _BindingState extends ConsumerState<ConnectionMonitorBinding>
    with WidgetsBindingObserver {
  Timer? _timer;
  late final ConnectionMonitor _monitor;
  @override
  void initState() {
    super.initState();
    _monitor = ref.read(connectionMonitorProvider.notifier).monitor;
    WidgetsBinding.instance.addObserver(this);
    _monitor.setForeground(
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
    );
    ref.listenManual(isStartProvider, (prev, next) {
      _monitor.observeRunning(next);
      if (next) unawaited(_monitor.refresh());
    }, fireImmediately: true);
    _updateTimer();
  }

  void _updateTimer() {
    _timer?.cancel();
    _timer = null;
    if (_monitor.isForeground) {
      _timer = Timer.periodic(const Duration(seconds: 5), (_) {
        unawaited(_monitor.refresh());
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _monitor.setForeground(state == AppLifecycleState.resumed);
    _updateTimer();
    if (_monitor.isForeground) unawaited(_monitor.refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _monitor.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
