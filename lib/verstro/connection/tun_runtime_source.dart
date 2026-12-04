import 'dart:async';
import 'connection_truth.dart';
import 'probe_adapter.dart';

/// 仅当前核心拥有的TUN及内核接口UP观察；不是规则、OS路由或公网证据。
final class TunRuntimeSnapshot {
  const TunRuntimeSnapshot._(
    this.instance,
    this.revision,
    this.confirmed,
    this.engineRunning,
  );
  final String instance, revision;
  final bool confirmed, engineRunning;
  static TunRuntimeSnapshot? parse(Object? value) {
    if (value is! Map) return null;
    const keys = {
      'schema',
      'instance',
      'revision',
      'supported',
      'engine_running',
      'tun_created',
      'interface_up',
    };
    if (value.length != keys.length ||
        !keys.every(value.containsKey) ||
        value['schema'] != 'verstro.tun-runtime/v1') {
      return null;
    }
    final instance = value['instance'], revision = value['revision'];
    if (instance is! String ||
        !RegExp(r'^[0-9a-f]{32}$').hasMatch(instance) ||
        instance.length != 32 ||
        revision is! String ||
        !RegExp(r'^(0|[1-9][0-9]{0,19})$').hasMatch(revision) ||
        (revision.length == 20 &&
            revision.compareTo('18446744073709551615') > 0)) {
      return null;
    }
    for (final name in [
      'supported',
      'engine_running',
      'tun_created',
      'interface_up',
    ]) {
      if (value[name] is! bool) return null;
    }
    final supported = value['supported'] as bool,
        engine = value['engine_running'] as bool,
        created = value['tun_created'] as bool,
        up = value['interface_up'] as bool;
    if ((up && !created) ||
        (created && (!engine || revision == '0')) ||
        (engine && !supported)) {
      return null;
    }
    return TunRuntimeSnapshot._(
      instance,
      revision,
      supported && engine && created && up,
      supported && engine,
    );
  }
}

/// 由调用方显式挂到生命周期；没有定时轮询、自动启动核心或发探针。
/// 刷新先撤证据；未收口只读查询至多一条，不靠timeout积累悬空请求。
final class TunRuntimeSource {
  TunRuntimeSource({
    required ProbeAdapter adapter,
    required Future<TunRuntimeSnapshot?> Function() read,
    this.timeout = const Duration(seconds: 1),
  }) : _adapter = adapter,
       _read = read {
    if (timeout <= Duration.zero) {
      throw ArgumentError('invalid_tun_source_timeout');
    }
  }
  final ProbeAdapter _adapter;
  final Future<TunRuntimeSnapshot?> Function() _read;
  final Duration timeout;
  Future<TunRuntimeSnapshot?>? _inFlight;
  ConnectionSession? _session;
  TunRuntimeSnapshot? _bound;
  int _serial = 0;
  bool _blocked = false, _disposed = false;

  bool get requiresNewSession => _blocked;

  Future<bool> refresh(ConnectionSession session) async {
    if (_disposed || !_adapter.tunnelUnconfirmed(session)) return false;
    final serial = ++_serial;
    if (!identical(_session, session)) {
      _session = session;
      _bound = null;
      _blocked = false;
    }
    if (_blocked || _inFlight != null) return false;
    final pending = _inFlight = Future<TunRuntimeSnapshot?>.sync(_read);
    unawaited(
      pending.then<void>(
        (_) {
          if (identical(_inFlight, pending)) _inFlight = null;
        },
        onError: (Object _, StackTrace _) {
          if (identical(_inFlight, pending)) _inFlight = null;
        },
      ),
    );
    TunRuntimeSnapshot? observed;
    try {
      observed = await pending.timeout(timeout);
    } catch (_) {
      return false;
    }
    if (_disposed ||
        serial != _serial ||
        !identical(_session, session) ||
        observed == null) {
      return false;
    }
    final bound = _bound;
    if (bound != null &&
        (bound.instance != observed.instance ||
            bound.revision != observed.revision)) {
      _blocked = true;
      return false; // 需要显式失效并建立新session，不把核心重载当旧代延续。
    }
    _bound = observed; // 首次合法观察即绑定，不等到接口UP。
    if (!observed.confirmed || !_adapter.tunnelConfirmed(session)) return false;
    return true;
  }

  void dispose() {
    _disposed = true;
    _serial++;
    final session = _session;
    if (session != null) _adapter.tunnelUnconfirmed(session);
    // 不拥有共享RPC连接，不能为此关闭整个核心或VPN；迟到查询仍由上面的处理器收口。
  }
}
