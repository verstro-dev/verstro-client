import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;
import 'dart:typed_data';
import 'connection_truth.dart';
import 'probe_adapter.dart';
import 'probe_protocol.dart';
import 'owned_probe_source.dart';
part 'native_probe_socket.dart';

const _failure = SocketException('probe_transport_failed');
typedef _Lookup =
    Future<List<InternetAddress>> Function(String, InternetAddressType);

// 直接调用基类，既不采用全局宽松证书/proxy override，也不改变它。
class _StrictHttp extends HttpOverrides {}

/// 专用原生HTTPS传输；前置TUN/配置/基线门与本轮socket路径证据分离。
/// 不配置正式origin、不安装到controller、不把DIRECT socket等同于TUN证据。
final class NativeProbeTransport {
  NativeProbeTransport({
    required int Function() clockMilliseconds,
    this.pathSource,
  }) : _clock = clockMilliseconds,
       _testPort = null,
       _testCertificate = null,
       _lookup = ((host, type) => InternetAddress.lookup(host, type: type));

  /// 仅供本地回环验证；不能通过此入口连接真实域名/非回环地址。
  NativeProbeTransport.loopbackTest({
    required int Function() clockMilliseconds,
    required int port,
    this.pathSource,
    List<int>? trustedCertificate,
    Future<List<InternetAddress>> Function(String, InternetAddressType)? lookup,
  }) : _clock = clockMilliseconds,
       _testPort = port,
       _testCertificate = trustedCertificate == null
           ? null
           : List.unmodifiable(trustedCertificate),
       _lookup =
           lookup ??
           ((_, type) async => [
             type == InternetAddressType.IPv4
                 ? InternetAddress.loopbackIPv4
                 : InternetAddress.loopbackIPv6,
           ]) {
    if (port <= 0 || port > 65535) throw ArgumentError('invalid_test_port');
  }
  final ProbePathSource? pathSource;
  final int Function() _clock;
  final int? _testPort;
  final List<int>? _testCertificate;
  final _Lookup _lookup;
  ProbeExchange open(ProbeRequest request) => _NativeExchange(this, request);
}

final class _NativeExchange implements ProbeExchange {
  _NativeExchange(this.owner, this.request) {
    final now = owner._clock();
    _deadline = min(request.deadlineMs, now + 10000);
    _dnsDeadline = min(min(request.dnsDeadlineMs, _deadline), now + 3000);
    _runner = Future<void>.microtask(_run);
    _totalTimer = Timer(Duration(milliseconds: _deadline - now), _stop);
  }
  final NativeProbeTransport owner;
  final ProbeRequest request;
  final _response = Completer<ProbeResponse>();
  final _body = ProbeBody();
  late final int _deadline, _dnsDeadline;
  late final Future<void> _runner;
  Timer? _totalTimer, _dnsTimer;
  bool _stopping = false, _dns = false, _tls = false, _connectedOnce = false;
  HttpClient? _client;
  HttpClientRequest? _httpRequest;
  ConnectionTask<RawSocket>? _tcpTask;
  RawSocket? _tcp;
  RawSecureSocket? _secure;
  _TlsEvents? _tlsEvents;
  _ProbeSocket? _socket;
  StreamSubscription<List<int>>? _bodySubscription;
  Future<void>? _closing;
  Future<void>? _finishingBody;
  ProbePathLease? _pathLease;
  bool _pathVerified = false;
  @override
  Future<ProbeResponse> get response => _response.future;

  void _check() {
    if (_stopping || owner._clock() >= _deadline) throw _failure;
  }

  void _completeFailure() {
    _body.fail();
    if (!_response.isCompleted) {
      _response.complete(
        ProbeResponse(
          status: 0,
          headers: const {},
          body: _body,
          dnsVerified: _dns,
          tlsVerified: _tls,
        ),
      );
    }
  }

  void _stop() {
    // 所有异步分支在run/close内消费异常；不向状态/日志传播网络原文。
    unawaited(close().then<void>((_) {}, onError: (Object _, StackTrace _) {}));
  }

  Future<void> _run() async {
    try {
      _check();
      _pathLease = owner.pathSource?.open(request);
      if (owner._testPort == null && _pathLease == null) throw _failure;
      if (owner.pathSource != null &&
          (_pathLease == null || !await _pathLease!.prepare())) {
        throw _failure;
      }
      _check();
      if (owner._testPort != null && !request.uri.host.endsWith('.test')) {
        throw _failure;
      }
      if (owner._clock() >= _dnsDeadline) throw _failure;
      final type = request.family == IpFamily.ipv4
          ? InternetAddressType.IPv4
          : InternetAddressType.IPv6;
      _dnsTimer = Timer(
        Duration(milliseconds: _dnsDeadline - owner._clock()),
        _stop,
      );
      // Dart lookup不能被取消：close等待它自然结束，迟到结果绝不拨号。
      final addresses = await owner._lookup(request.uri.host, type);
      _dnsTimer?.cancel();
      _check();
      if (owner._clock() >= _dnsDeadline) throw _failure;
      final matches = addresses.where((address) => address.type == type);
      if (matches.isEmpty) throw _failure;
      final address = matches.first; // 单地址，不重试/跨族fallback。
      if (owner._testPort != null && !address.isLoopback) throw _failure;
      _dns = true;
      final context = SecurityContext(
        withTrustedRoots: owner._testPort == null,
      );
      final certificate = owner._testCertificate;
      if (certificate != null) context.setTrustedCertificatesBytes(certificate);
      final client = _client = _StrictHttp().createHttpClient(context)
        ..findProxy = ((_) => 'DIRECT')
        ..autoUncompress = false
        ..userAgent = null
        ..maxConnectionsPerHost = 1;
      client.connectionFactory = (uri, proxyHost, proxyPort) async {
        _check();
        if (_connectedOnce ||
            uri != request.uri ||
            proxyHost != null ||
            proxyPort != null) {
          throw _failure;
        }
        _connectedOnce = true;
        return ConnectionTask.fromSocket(_connect(address, context), _stop);
      };
      final outgoing = _httpRequest = await client.openUrl(
        request.method,
        request.uri,
      );
      _check();
      if (_pathLease != null) {
        _pathVerified = await _pathLease!.confirm();
        _check();
        if (!_pathVerified) throw _failure;
      }
      outgoing.followRedirects = false;
      outgoing.persistentConnection = false;
      request.headers.forEach(outgoing.headers.set);
      outgoing.headers.set('cache-control', 'no-store');
      outgoing.headers.set('accept-encoding', 'identity');
      final incoming = await outgoing.close();
      _check();
      if (_pathLease != null && !await _pathLease!.confirm()) throw _failure;
      _check();
      // 固定小响应不需压缩。SDK可接受缺gzip trailer的流，不能把onDone当完整性证据。
      final encoding = incoming.headers['content-encoding'];
      if (encoding != null &&
          (encoding.length != 1 ||
              encoding.single.trim().toLowerCase() != 'identity')) {
        throw _failure;
      }
      // 只保留解码器所需字段；不把Set-Cookie原文或诊断头带出传输层。
      final headers = <String, List<String>>{};
      for (final name in [
        'content-type',
        'cache-control',
        'cdn-cache-control',
      ]) {
        final values = incoming.headers[name];
        if (values != null) headers[name] = List.of(values);
      }
      if (incoming.headers['set-cookie'] != null) {
        headers['set-cookie'] = ['present'];
      }
      _response.complete(
        ProbeResponse(
          status: incoming.statusCode,
          pathVerified: _pathVerified,
          headers: headers,
          body: _body,
          dnsVerified: _dns,
          tlsVerified: _tls,
        ),
      );
      _bodySubscription = incoming.listen(
        (bytes) {
          if (_stopping) return;
          if (owner._clock() >= _deadline) {
            _stop();
            return;
          }
          _body.add(bytes); // 只接受identity，通道累计最多4KiB。
          if (_body.isClosed) _stop();
        },
        onError: (Object _, StackTrace _) {
          _completeFailure();
          _stop();
        },
        onDone: () {
          _finishingBody = _finishBody();
        },
      );
    } catch (_) {
      _completeFailure();
      _stop();
    }
  }

  Future<void> _finishBody() async {
    try {
      if (_pathLease != null && !await _pathLease!.confirm()) throw _failure;
      _check();
      _body.finish();
    } catch (_) {
      _body.fail();
    }
    _stop();
  }

  Future<Socket> _connect(
    InternetAddress address,
    SecurityContext context,
  ) async {
    _check();
    final task = _tcpTask = await RawSocket.startConnect(
      address,
      owner._testPort ?? 443,
    );
    if (_stopping) task.cancel();
    final tcp = _tcp = await task.socket;
    _check();
    // 绑定真实端点，不等待 tracker；TLS 嗅探/远端拨号可继续推进。
    if (_pathLease != null && !await _pathLease!.bind(tcp)) throw _failure;
    _check();
    // 保留TCP所有权：TLS握手未返回时也能关闭真正的底层连接。
    final events = _tlsEvents = _TlsEvents(tcp);
    final secure = _secure = await RawSecureSocket.secure(
      tcp,
      subscription: events.subscription,
      host: request.uri.host,
      context: context,
      supportedProtocols: ['http/1.1'],
    );
    _check();
    _tls = true;
    return _socket = _ProbeSocket(secure);
  }

  @override
  Future<void> close() {
    if (_closing != null) return _closing!;
    final done = Completer<void>();
    _closing = done.future; // client.close会重入factory.cancel，先发布唯一关闭Future。
    _close().then(
      done.complete,
      onError: (Object _, StackTrace _) {
        done.completeError(_failure);
      },
    );
    return done.future;
  }

  Future<void> _close() async {
    _stopping = true;
    _totalTimer?.cancel();
    _dnsTimer?.cancel();
    _completeFailure();
    _httpRequest?.abort(_failure);
    _client?.close(force: true);
    _tcpTask?.cancel();
    if (!_tls) _tlsEvents?.abort();
    // 先终止物理I/O，再等待异步消费者；不能反过来等一个永远不结束的慢流。
    await _tcp?.close();
    await _secure?.close();
    await _socket?.release();
    await _bodySubscription?.cancel();
    await _runner;
    await _finishingBody;
    await _pathLease?.close();
    await _tlsEvents?.close();
    // 覆盖取消与await startConnect/握手返回同一轮事件循环的竞争。
    _tcpTask?.cancel();
    await _tcp?.close();
    await _secure?.close();
    await _socket?.release();
    await _bodySubscription?.cancel();
  }
}
