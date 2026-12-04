import 'dart:async';
import 'connection_truth.dart';
import 'probe_adapter.dart';
import 'tun_runtime_source.dart';

/// 内存中的启动操作代号，不是身份/业务凭证，不能跨monitor实例复用。
final class ConnectionOperation {
  ConnectionOperation._(this.owner, this.epoch);
  final ConnectionMonitor owner;
  final int epoch;
}

/// 首版只观察本地核心，不接受policy/origin/transport，不能发起公网探针。
/// 生命周期所有者长期复用同一实例，不能重建它绕过共享RPC未收口门。
final class ConnectionMonitor {
  ConnectionMonitor({
    required int Function() clock,
    required Future<TunRuntimeSnapshot?> Function() read,
    this.onChanged,
  }) : _adapter = ProbeAdapter(clockMilliseconds: clock, policy: null) {
    _source = TunRuntimeSource(
      adapter: _adapter,
      read: () async {
        final session = _session;
        final value = await read();
        if (!_disposed &&
            session != null &&
            identical(session, _session) &&
            _foreground &&
            _requested &&
            _mutations == 0 &&
            value != null) {
          if (value.engineRunning) {
            _adapter.engineRunning(session);
          } else {
            _adapter.engineFailed(session);
          }
        }
        return value;
      },
    );
  }
  final ProbeAdapter _adapter;
  late final TunRuntimeSource _source;
  final void Function()? onChanged;
  ConnectionSession? _session;
  int _configuration = 0, _network = 0, _account = 0, _mutations = 0;
  int _operationEpoch = 0;
  bool _mayAdoptRunning = true;
  bool _foreground = true, _requested = false, _busy = false, _disposed = false;
  ConnectionSnapshot get snapshot => _adapter.snapshot;
  bool get isForeground => _foreground;
  bool get isRequested => _requested;
  ConnectionContext get _context => ConnectionContext(
    configurationRevision: _configuration,
    networkEpoch: _network,
    accountEpoch: _account,
  );
  void _emit() {
    if (!_disposed) onChanged?.call();
  }

  ConnectionOperation captureOperation() =>
      ConnectionOperation._(this, _operationEpoch);
  bool isCurrent(ConnectionOperation? operation) =>
      !_disposed &&
      operation != null &&
      identical(operation.owner, this) &&
      operation.epoch == _operationEpoch;
  ConnectionOperation start() {
    if (!_disposed && !_requested) {
      _operationEpoch++;
      _mayAdoptRunning = false;
      _requested = true;
      _session = _adapter.start(_context);
      _emit();
    }
    return captureOperation();
  }

  /// 计时只可在首次挂载收养已运行核心；撤销后绝不能重新授权start。
  void observeRunning(bool running) {
    if (_disposed) return;
    if (running) {
      if (_mayAdoptRunning) start();
    } else if (_mutations == 0) {
      stop();
    }
  }

  void stop() {
    if (_disposed) return;
    _operationEpoch++;
    _mayAdoptRunning = false;
    _requested = false;
    _session = null;
    _adapter.disconnect();
    _emit();
  }

  void accountChanged() {
    _account++;
    stop();
  }

  void invalidate({bool network = false}) {
    if (_disposed) return;
    if (network) {
      _network++;
    } else {
      _configuration++;
    }
    if (_requested) {
      final phase = snapshot.phase;
      _session =
          phase == ConnectionPhase.failed ||
              phase == ConnectionPhase.disconnected
          ? _adapter.start(_context)
          : _adapter.invalidate(_context);
    }
    _emit();
  }

  void beginMutation() {
    if (!_disposed) {
      _mutations++;
      invalidate();
    }
  }

  void endMutation() {
    if (_mutations > 0) _mutations--;
  }

  void setForeground(bool value) {
    if (_disposed || _foreground == value) return;
    _foreground = value;
    invalidate(network: true);
  }

  Future<void> refresh() async {
    if (_disposed || !_foreground || !_requested || _mutations > 0 || _busy) {
      return;
    }
    // 超时/曾未运行不是永久停止观察；合法意图下仅换本地session，不启动核心。
    if (snapshot.phase == ConnectionPhase.failed &&
        snapshot.reason != ConnectionReason.clockDiscontinuity) {
      _configuration++;
      _session = _adapter.start(_context);
    }
    final session = _session;
    if (session == null) return;
    _busy = true;
    try {
      final confirmed = await _source.refresh(session);
      if (_disposed || !identical(session, _session) || !_foreground) return;
      if (_source.requiresNewSession) {
        invalidate(); // 此轮只失效；下一次显式/有界刷新才读取新代。
      } else if (confirmed) {
        // 无policy：beginProbe只生成probeNotConfigured，绝不建立请求。
        await _adapter.verify(session);
      }
    } finally {
      _busy = false;
      _emit();
    }
  }

  Future<void> retry() async {
    invalidate();
    await refresh();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _session = null;
    _source.dispose();
    unawaited(_adapter.dispose()); // 没有传输入口，无socket或DNS可遗留。
  }
}
