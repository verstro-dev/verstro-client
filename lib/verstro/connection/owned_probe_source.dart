import 'dart:async';
import 'dart:io';
import 'probe_protocol.dart';
import 'tun_runtime_source.dart';

/// 每个 exchange 唯一资源所有者。prepare 是配置核对，不是实际路径。
abstract interface class ProbePathSource {
  ProbePathLease? open(ProbeRequest request);
}

abstract interface class ProbePathLease {
  Future<bool> prepare();
  Future<bool> bind(RawSocket socket);
  Future<bool> confirm();
  Future<void> close();
}

/// 显式冻结当前核心来源及节点；正式 Monitor 不构造它、不携带生产 policy。
/// 不调用全量连接 API。invoke 必须直到真实回复/IPC关闭才完成，不能以 timeout 假收口。
final class CoreOwnedProbeSource implements ProbePathSource {
  CoreOwnedProbeSource({
    required this.runtime,
    required this.leaf,
    required this.clock,
    required this.isCurrent,
    required this.invoke,
  });
  final TunRuntimeSnapshot runtime;
  final String leaf;
  final int Function() clock;
  final bool Function(ProbeRequest) isCurrent;
  final Future<Object?> Function(Map<String, Object?>) invoke;
  static int _nextSerial = 0;
  _CoreLease? _active;
  bool _failed = false;
  @override
  ProbePathLease? open(ProbeRequest request) {
    if (_failed ||
        _active != null ||
        !runtime.confirmed ||
        request.ticket == null ||
        !isCurrent(request) ||
        clock() >= request.deadlineMs) {
      return null;
    }
    return _active = _CoreLease(this, request);
  }
}

final class _CoreLease implements ProbePathLease {
  _CoreLease(this.owner, this.request) {
    final t = request.ticket!, s = t.session, c = s.context;
    _scope = {
      'serial': '${++CoreOwnedProbeSource._nextSerial}',
      'token': request.nonce,
      'instance': owner.runtime.instance,
      'revision': owner.runtime.revision,
      'scope':
          '${s.generation}:${c.configurationRevision}:${c.networkEpoch}:${c.accountEpoch}:${t.attempt}',
    };
  }
  final CoreOwnedProbeSource owner;
  final ProbeRequest request;
  late final Map<String, Object?> _scope;
  Future<Object?>? _pending;
  Future<void>? _closing;
  bool _started = false, _prepared = false, _bound = false, _stopping = false;
  bool get _current =>
      !_stopping &&
      owner.isCurrent(request) &&
      owner.clock() < request.deadlineMs;
  static String _verdict(Object? value) {
    if (value is! Map ||
        value.length != 2 ||
        value['schema'] != 'verstro.owned-probe/v1' ||
        value['verdict'] is! String) {
      return 'unknown';
    }
    return value['verdict'] as String;
  }

  Future<String> _call(
    String op, [
    Map<String, Object?> extra = const {},
  ]) async {
    if (_pending != null) return 'unknown';
    final p = _pending = Future<Object?>.sync(
      () => owner.invoke({..._scope, 'op': op, ...extra}),
    );
    try {
      return _verdict(await p);
    } catch (_) {
      return 'unknown';
    } finally {
      if (identical(_pending, p)) _pending = null;
    }
  }

  @override
  Future<bool> prepare() async {
    if (_started || !_current) return false;
    _started = true;
    final result = await _call('begin', {
      'host': request.uri.host,
      'leaf': owner.leaf,
      'ttl_ms': (request.deadlineMs - owner.clock()).clamp(1, 10000),
    });
    return _prepared = _current && result == 'configured';
  }

  @override
  Future<bool> bind(RawSocket socket) async {
    if (!_current || !_prepared || _bound) return false;
    String endpoint(InternetAddress a, int p) =>
        a.type == InternetAddressType.IPv6
        ? '[${a.address}]:$p'
        : '${a.address}:$p';
    final result = await _call('bind', {
      'source': endpoint(socket.address, socket.port),
      'destination': endpoint(socket.remoteAddress, socket.remotePort),
    });
    return _bound = _current && result == 'bound';
  }

  @override
  Future<bool> confirm() async {
    if (!_current || !_bound) return false;
    final result = await _call('read');
    return _current && result == 'matched';
  }

  @override
  Future<void> close() {
    if (_closing != null) return _closing!;
    _stopping = true;
    return _closing = _close();
  }

  Future<void> _close() async {
    final p = _pending;
    if (p != null) {
      try {
        await p;
      } catch (_) {}
    }
    // 等待 _call 的 finally 释放真实在飞门，不遗留迟到 begin 的规则租约。
    if (_started) {
      final v = await _call('release');
      if (v != 'released') owner._failed = true;
    }
    if (identical(owner._active, this)) owner._active = null;
    if (owner._failed) throw StateError('probe_path_release_unconfirmed');
  }
}
