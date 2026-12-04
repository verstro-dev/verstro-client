import 'dart:async';
import 'dart:convert';
import 'dart:io' show InternetAddress, InternetAddressType;
import 'dart:math';
import 'connection_truth.dart';

/// 只描述请求合同；此模块不创建HTTP客户端或解析DNS。
class ProbeRequest {
  ProbeRequest({
    required String origin,
    required this.nonce,
    required this.family,
    required this.deadlineMs,
    required this.dnsDeadlineMs,
    this.ticket,
  }) : uri = endpoint(origin) {
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(nonce) ||
        nonce.length != 32 ||
        deadlineMs <= 0 ||
        dnsDeadlineMs <= 0 ||
        dnsDeadlineMs > deadlineMs) {
      throw ArgumentError('invalid_probe_request');
    }
  }
  final ProbeTicket? ticket;
  final Uri uri;
  final String nonce;
  final IpFamily family;
  final int deadlineMs, dnsDeadlineMs;
  String get method => 'GET';
  bool get followRedirects => false;
  bool get useExplicitProxy => false;
  Map<String, String> get headers => Map.unmodifiable({
    'X-Verstro-Probe-Nonce': nonce,
    'Accept': 'application/json',
  });
  static Uri endpoint(String origin) {
    final u = Uri.tryParse(origin);
    if (u == null ||
        u.scheme != 'https' ||
        u.host.isEmpty ||
        u.userInfo.isNotEmpty ||
        u.port != 443 ||
        u.path.isNotEmpty ||
        u.hasQuery ||
        u.hasFragment ||
        (origin != u.origin && origin != '${u.origin}:443')) {
      throw ArgumentError('invalid_probe_origin');
    }
    return u.replace(path: '/v1/observe');
  }

  static String newNonce() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}

/// 协议自有的有界响应通道：不是任意外部Stream，不接收onCancel或原始异常。
/// producer只传解压后的chunk/结束/失败；真正I/O清理由ProbeExchange.close唯一负责。
final class ProbeBody {
  ProbeBody();
  factory ProbeBody.fromBytes(List<int> bytes) => ProbeBody()
    ..add(bytes)
    ..finish();
  final _done = Completer<List<int>?>();
  final _bytes = <int>[];
  bool _closed = false, _cancelled = false;
  bool get isClosed => _closed;
  bool get isCancelled => _cancelled;
  void add(List<int> bytes) {
    if (_closed) {
      return;
    }
    // 订阅/解码开始前也限额，空chunk不制造排队事件。
    if (bytes.length > 4096 - _bytes.length) {
      fail();
      return;
    }
    _bytes.addAll(bytes);
  }

  void finish() {
    if (_closed) {
      return;
    }
    _closed = true;
    _done.complete(List<int>.unmodifiable(_bytes));
    _bytes.clear();
  }

  void fail() {
    if (_closed) {
      return;
    }
    _closed = true;
    _bytes.clear();
    _done.complete(null); // 永不跨错误zone传播失败Future或原始异常。
  }

  void cancel() {
    _cancelled = true;
    fail();
  }
}

/// 传输边界的输入；DNS/TLS默认未知，不能凭HTTP200推导通过。
class ProbeResponse {
  ProbeResponse({
    required this.status,
    required Map<String, List<String>> headers,
    required this.body,
    this.dnsVerified = false,
    this.tlsVerified = false,
    this.pathVerified = false,
  }) : headers = Map.unmodifiable(
         headers.map((k, v) => MapEntry(k, List<String>.unmodifiable(v))),
       );
  final int status;
  final Map<String, List<String>> headers;

  /// 必须是解压后的字节流；限额不依赖Content-Length。
  final ProbeBody body;
  final bool dnsVerified, tlsVerified, pathVerified;
}

String? _addressKey(String text, IpFamily family) {
  if (text.isEmpty ||
      text.trim() != text ||
      text.contains('%') ||
      text.contains('[') ||
      text.contains(']')) {
    return null;
  }
  if (family == IpFamily.ipv4 &&
      !RegExp(
        r'^(0|[1-9][0-9]{0,2})(\.(0|[1-9][0-9]{0,2})){3}$',
      ).hasMatch(text)) {
    return null;
  }
  final address = InternetAddress.tryParse(text); // 仅解析字面量，无网络。
  final type = family == IpFamily.ipv4
      ? InternetAddressType.IPv4
      : InternetAddressType.IPv6;
  if (address == null || address.type != type) {
    return null;
  }
  final bytes = address.rawAddress;
  if (family == IpFamily.ipv6 &&
      bytes.take(10).every((v) => v == 0) &&
      bytes[10] == 255 &&
      bytes[11] == 255) {
    return null;
  }
  return bytes.join('.');
}

/// 由独立批准的基线构建；绝不能用本轮响应学习白名单。
class ProbeEgressBaseline {
  ProbeEgressBaseline(
    Map<IpFamily, Set<String>> addresses, {
    required this.version,
  }) {
    if (version <= 0) {
      throw ArgumentError('invalid_egress_baseline');
    }
    for (final entry in addresses.entries) {
      final keys = <String>{};
      for (final address in entry.value) {
        final key = _addressKey(address, entry.key);
        if (key == null) {
          throw ArgumentError('invalid_egress_baseline');
        }
        keys.add(key);
      }
      _keys[entry.key] = Set.unmodifiable(keys);
    }
  }
  final int version;
  final Map<IpFamily, Set<String>> _keys = {};
  bool hasFamily(IpFamily family) => _keys[family]?.isNotEmpty ?? false;
  bool matches(IpFamily family, String address) =>
      _keys[family]?.contains(_addressKey(address, family)) ?? false;
}

class ProbeOutcome {
  const ProbeOutcome({
    this.payload = ProbeCheck.failed,
    this.nonce = ProbeCheck.unknown,
    this.egress = ProbeCheck.unknown,
    this.family = ProbeCheck.unknown,
  });
  final ProbeCheck payload, nonce, egress, family;
}

bool _validHeaders(Map<String, List<String>> source) {
  final h = <String, List<String>>{};
  for (final entry in source.entries) {
    h.putIfAbsent(entry.key.toLowerCase(), () => []).addAll(entry.value);
  }
  String? one(String name) => h[name]?.length == 1 ? h[name]!.single : null;
  bool noStore(String name) =>
      one(name)?.split(',').any((v) => v.trim().toLowerCase() == 'no-store') ??
      false;
  return h['set-cookie'] == null &&
      RegExp(
        r'^application/json(?:\s*;\s*charset=utf-8)?$',
        caseSensitive: false,
      ).hasMatch(one('content-type') ?? '') &&
      noStore('cache-control') &&
      noStore('cdn-cache-control');
}

// 合同是仅标量的固定五字段对象；逐token读取以拒绝JSON Map静默覆盖重复键。
final _stringToken = RegExp(
  r'"(?:[^"\\\x00-\x1f]|\\(?:["\\/bfnrt]|u[0-9a-fA-F]{4}))*"',
);
final _numberToken = RegExp(
  r'-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?',
);
Map<String, Object?> _flatObject(String input) {
  var pos = 0;
  void whitespace() {
    while (pos < input.length && ' \t\r\n'.contains(input[pos])) {
      pos++;
    }
  }

  void require(String char) {
    whitespace();
    if (pos >= input.length || input[pos++] != char) {
      throw const FormatException('invalid_probe_payload');
    }
  }

  String token(RegExp pattern) {
    whitespace();
    final m = pattern.matchAsPrefix(input, pos);
    if (m == null) {
      throw const FormatException('invalid_probe_payload');
    }
    pos = m.end;
    return m.group(0)!;
  }

  final result = <String, Object?>{};
  require('{');
  while (true) {
    final key = jsonDecode(token(_stringToken)) as String;
    if (result.containsKey(key)) {
      throw const FormatException('invalid_probe_payload');
    }
    require(':');
    whitespace();
    final raw = token(
      pos < input.length && input[pos] == '"' ? _stringToken : _numberToken,
    );
    result[key] = jsonDecode(raw);
    whitespace();
    if (pos < input.length && input[pos] == '}') {
      pos++;
      break;
    }
    require(',');
  }
  whitespace();
  if (pos != input.length) {
    throw const FormatException('invalid_probe_payload');
  }
  return result;
}

Future<ProbeOutcome> decodeProbeResponse(
  ProbeResponse response, {
  required String nonce,
  required IpFamily family,
  required ProbeEgressBaseline baseline,
  Future<void>? cancelled,
}) async {
  try {
    if (response.status != 200 || !_validHeaders(response.headers)) {
      return const ProbeOutcome();
    }
    unawaited(
      cancelled?.then(
        (_) => response.body.cancel(),
        onError: (Object _, StackTrace _) => response.body.cancel(),
      ),
    );
    final bytes = await response.body._done.future;
    if (bytes == null || response.body.isCancelled) {
      return const ProbeOutcome();
    }
    final value = _flatObject(utf8.decode(bytes, allowMalformed: false));
    const keys = {'schema', 'nonce', 'observed_ip', 'ip_family', 'source'};
    if (value.length != keys.length ||
        !keys.every(value.containsKey) ||
        value['schema'] != 'verstro.connectivity-observation/v1' ||
        value['source'] != 'cloudflare_edge_peer' ||
        value['nonce'] is! String ||
        value['ip_family'] is! int ||
        !{4, 6}.contains(value['ip_family']) ||
        value['observed_ip'] is! String) {
      return const ProbeOutcome();
    }
    final actualFamily = value['ip_family'] == 4
        ? IpFamily.ipv4
        : IpFamily.ipv6;
    final address = value['observed_ip'] as String;
    if (_addressKey(address, actualFamily) == null) {
      return const ProbeOutcome();
    }
    return ProbeOutcome(
      payload: ProbeCheck.passed,
      nonce: value['nonce'] == nonce ? ProbeCheck.passed : ProbeCheck.failed,
      family: actualFamily == family ? ProbeCheck.passed : ProbeCheck.failed,
      egress: actualFamily == family && baseline.matches(family, address)
          ? ProbeCheck.passed
          : ProbeCheck.failed,
    );
  } catch (_) {
    // 原始输入/异常不得流向状态、日志或存储。
    return const ProbeOutcome();
  } finally {
    response.body.cancel();
  }
}
