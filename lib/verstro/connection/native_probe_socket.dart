part of 'native_probe_transport.dart';

/// 把已完成握手的RawSecureSocket交给SDK HTTP解析器。
/// 保留底层关闭能力；不实现HTTP语法，不支持detach/再次升级TLS。
final class _ProbeSocket extends Stream<Uint8List> implements Socket {
  _ProbeSocket(this.raw) {
    raw.readEventsEnabled = false;
    raw.writeEventsEnabled = false;
    _input = StreamController<Uint8List>(
      onListen: () {
        if (!_ended) raw.readEventsEnabled = true;
      },
      onPause: () {
        if (!_ended) raw.readEventsEnabled = false;
      },
      onResume: () {
        if (!_ended) raw.readEventsEnabled = true;
      },
      onCancel: release,
    );
    _sink = IOSink(_ProbeWriter(this));
    // IOSink.done独立于flush；从创建时消费其失败，禁止悬空错误。
    unawaited(
      _sink.done.then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    );
    _events = raw.listen(
      (event) {
        if (_ended) return;
        switch (event) {
          case RawSocketEvent.read:
            final bytes = raw.read(4096);
            if (bytes != null && bytes.isNotEmpty) {
              _received += bytes.length;
              // 先于HTTP parser限制头/体总明文；identity协议体另由ProbeBody限制4KiB。
              if (_received > 16384) {
                _input.addError(_failure);
                destroy();
              } else {
                _input.add(bytes);
              }
            }
          case RawSocketEvent.write:
            _wakeWriter();
          case RawSocketEvent.readClosed:
            unawaited(_input.close());
          case RawSocketEvent.closed:
            _end();
        }
      },
      onError: (Object _, StackTrace _) {
        if (!_input.isClosed) _input.addError(_failure);
        _end();
      },
      onDone: _end,
    );
  }
  final RawSecureSocket raw;
  late final StreamController<Uint8List> _input;
  late final IOSink _sink;
  late final StreamSubscription<RawSocketEvent> _events;
  Completer<void>? _writable;
  bool _ended = false;
  int _received = 0;
  Future<void>? _released;

  void _wakeWriter() {
    final pending = _writable;
    _writable = null;
    if (pending != null && !pending.isCompleted) pending.complete();
  }

  void _end() {
    _ended = true;
    _wakeWriter();
    if (!_input.isClosed) unawaited(_input.close());
  }

  Future<void> _writeBytes(List<int> bytes) async {
    var offset = 0;
    while (offset < bytes.length) {
      if (_ended) throw _failure;
      final written = raw.write(bytes, offset);
      offset += written;
      if (offset < bytes.length) {
        final waiter = _writable = Completer<void>();
        raw.writeEventsEnabled = true;
        await waiter.future;
      }
    }
  }

  Future<void> release() => _released ??= _release();
  Future<void> _release() async {
    _end();
    await raw.close();
    await _events.cancel();
  }

  @override
  StreamSubscription<Uint8List> listen(
    void Function(Uint8List)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => _input.stream.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
  @override
  void destroy() {
    unawaited(release());
  }

  @override
  InternetAddress get address => raw.address;
  @override
  InternetAddress get remoteAddress => raw.remoteAddress;
  @override
  int get port => raw.port;
  @override
  int get remotePort => raw.remotePort;
  @override
  bool setOption(SocketOption option, bool enabled) =>
      raw.setOption(option, enabled);
  @override
  Uint8List getRawOption(RawSocketOption option) => raw.getRawOption(option);
  @override
  void setRawOption(RawSocketOption option) => raw.setRawOption(option);
  @override
  Encoding get encoding => _sink.encoding;
  @override
  set encoding(Encoding value) {
    _sink.encoding = value;
  }

  @override
  void add(List<int> data) => _sink.add(data);
  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      throw UnsupportedError('probe_socket_add_error');
  @override
  Future<void> addStream(Stream<List<int>> stream) => _sink.addStream(stream);
  @override
  void write(Object? object) => _sink.write(object);
  @override
  void writeAll(Iterable objects, [String separator = '']) =>
      _sink.writeAll(objects, separator);
  @override
  void writeCharCode(int charCode) => _sink.writeCharCode(charCode);
  @override
  void writeln([Object? object = '']) => _sink.writeln(object);
  @override
  Future<void> flush() => _sink.flush();
  @override
  Future<void> close() async {
    await _sink.close();
  }

  @override
  Future<void> get done async {
    await _sink.done;
  }
}

final class _ProbeWriter implements StreamConsumer<List<int>> {
  _ProbeWriter(this.socket);
  final _ProbeSocket socket;
  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final bytes in stream) {
      await socket._writeBytes(bytes);
    }
  }

  @override
  Future<void> close() async {
    if (!socket._ended) socket.raw.shutdown(SocketDirection.send);
  }
}

/// SDK本地raw.close只发onDone，慢握手Future可能不结束。
/// 通过secure公开的subscription入口交付固定取消错误，再关闭真实socket。
final class _TlsEvents {
  _TlsEvents(RawSocket socket) {
    _events = StreamController<RawSocketEvent>(sync: true);
    subscription = _events.stream.listen(null);
    _source = socket.listen(
      _events.add,
      onError: (Object _, StackTrace _) {
        if (!_events.isClosed) _events.addError(_failure);
      },
      onDone: () {
        if (!_events.isClosed) unawaited(_events.close());
      },
    );
  }
  late final StreamController<RawSocketEvent> _events;
  late final StreamSubscription<RawSocketEvent> subscription, _source;
  void abort() {
    if (!_events.isClosed) _events.addError(_failure);
  }

  Future<void> close() async {
    await _source.cancel();
    await subscription.cancel();
    if (!_events.isClosed) await _events.close();
  }
}
