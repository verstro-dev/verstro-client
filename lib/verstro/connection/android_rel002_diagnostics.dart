import 'dart:async';
import 'dart:convert';

import '../verstro_flags.dart';

bool androidRel002DiagnosticsAllowed({
  required bool isAndroid,
  required String packageName,
  bool optIn = kAndroidRel002Diagnostics,
}) => optIn && isAndroid && packageName == 'com.verstro.app.dev';

/// Isolated diagnostic session; never returns raw core payloads.
class AndroidRel002Diagnostics {
  AndroidRel002Diagnostics({
    required void Function(Duration remaining) startLog,
    required void Function() stopLog,
    required void Function(String) emit,
    Duration Function()? elapsed,
  }) : _startLog = startLog,
       _stopLog = stopLog,
       _emit = emit {
    _elapsed = elapsed ?? (() => _clock.elapsed);
  }

  static const _limit = Duration(minutes: 10);
  static const _prefix = 'VERSTRO_REL002_DIAG ';
  static final _destination = RegExp(
    r'^\[(TCP|UDP)\] [^>]+ --> www\.cloudflare\.com:443(?: |$)',
  );
  static final _privateStage = RegExp(
    r'^\[VERSTRO_REL002_STAGE v1\] (us-buyvm-1-reality|sgp-1-reality) '
    r'(tcp_connect|stream_setup|first_read|first_write) '
    r'(entered|returned|timeout|eof|reset|closed|refused|unsupported|error)$',
  );
  static const _routes = {
    'us-buyvm-1-reality': 'us-buyvm-1-reality',
    'us-buyvm-1-ss': 'us-buyvm-1-ss',
    'sgp-1-reality': 'sgp-1-reality',
    'sgp-1-ss': 'sgp-1-ss',
    'DIRECT': 'direct',
    'REJECT': 'reject',
  };

  final void Function(Duration remaining) _startLog;
  final void Function() _stopLog;
  final void Function(String) _emit;
  final _clock = Stopwatch();
  late final Duration Function() _elapsed;
  Timer? _timer;
  bool _started = false;
  bool _subscribed = false;
  bool _seenCoreEvent = false;
  bool _closed = false;
  int _records = 0;

  void start() {
    if (_started || _closed) return;
    _started = true;
    _clock.start();
    _timer = Timer(_limit, close);
    _captureStatus('started');
  }

  // Only called for a currently connected core. Its readiness must not reset
  // the capture deadline or leave a pending startLog waiting past disposal.
  void onReady() {
    if (!_started || _closed || _subscribed) return;
    final elapsed = _elapsed();
    if (elapsed.isNegative || elapsed >= _limit) {
      close();
      return;
    }
    _subscribed = true;
    _captureStatus('subscription_requested');
    _startLog(_limit - elapsed);
  }

  void onLog(String payload) {
    if (!_subscribed || _closed) return;
    final elapsed = _elapsed();
    if (elapsed.isNegative || elapsed >= _limit) {
      close();
      return;
    }
    if (!_seenCoreEvent) {
      _seenCoreEvent = true;
      _captureStatus('core_event_seen');
    }
    if (payload.length > 8192 ||
        payload.contains('\n') ||
        payload.contains('\r')) {
      return;
    }
    final record = _sanitize(payload);
    if (record == null) return;
    _write(record);
  }

  // These are local capture facts, never subscription acknowledgements or
  // forwarding success. They share the same total 16-record privacy budget.
  void _captureStatus(String result) => _write({
    'target': null,
    'transport': 'unknown',
    'route': 'unknown',
    'phase': 'capture',
    'result': result,
  });

  void _write(Map<String, String?> record) {
    if (_closed || _records >= 16) return;
    _records++;
    _emit('$_prefix${jsonEncode(record)}');
    if (_records >= 16) close();
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _timer?.cancel();
    _clock.stop();
    if (_subscribed) _stopLog();
  }

  static Map<String, String?>? _sanitize(String payload) {
    final stage = _privateStage.firstMatch(payload);
    if (stage != null &&
        (stage.group(3) != 'entered' ||
            stage.group(2) == 'first_read' ||
            stage.group(2) == 'first_write')) {
      return {
        'target': 'www.cloudflare.com',
        'transport': 'tcp',
        'route': stage.group(1),
        'phase': stage.group(2),
        // "returned" only describes the call boundary, never TLS/HTTP success.
        'result': stage.group(3),
      };
    }
    if (payload == '[TUN] default interface lost by monitor' ||
        payload.startsWith('[TUN] get tun name failed for fd ')) {
      return {
        'target': null,
        'transport': 'unknown',
        'route': 'unknown',
        'phase': 'tun',
        'result': payload == '[TUN] default interface lost by monitor'
            ? 'interface_lost'
            : 'name_unavailable',
      };
    }
    final match = _destination.firstMatch(payload);
    if (match == null) return null;
    final errorIndex = payload.indexOf(' error: ', match.end - 1);
    final usingIndex = payload.indexOf(' using ', match.end - 1);
    if (errorIndex < 0 && usingIndex < 0) return null;
    var route = 'unknown';
    var phase = 'route';
    var result = 'route_observed';
    if (errorIndex >= 0) {
      final proxy = RegExp(r'^\[(?:TCP|UDP)\] dial (\S+) ').firstMatch(payload);
      route = _routes[proxy?.group(1)] ?? 'unknown';
      final error = payload.substring(errorIndex + 8).toLowerCase();
      phase = error.contains('lookup ') || error.contains('dns')
          ? 'dns'
          : error.contains('tls') || error.contains('x509')
          ? 'tls'
          : 'dial';
      result = error.contains('timeout') || error.contains('timed out')
          ? 'timeout'
          : error.contains('eof')
          ? 'eof'
          : error.contains('reset')
          ? 'reset'
          : error.contains('closed')
          ? 'closed'
          : error.contains('refused')
          ? 'refused'
          : error.contains('unsupported')
          ? 'unsupported'
          : 'error';
    } else {
      final chain = payload.substring(usingIndex + 7);
      final leaf = chain.endsWith(']')
          ? chain.substring(chain.lastIndexOf('[') + 1, chain.length - 1)
          : chain;
      route = _routes[leaf] ?? 'unknown';
    }
    return {
      'target': 'www.cloudflare.com',
      'transport': match.group(1)!.toLowerCase(),
      'route': route,
      'phase': phase,
      'result': result,
    };
  }
}
