import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/probe_adapter.dart';
import 'package:fl_clash/verstro/connection/tun_runtime_source.dart';

Map<String, Object> wire({
  bool up = true,
  String revision = '1',
  String instance = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
}) => {
  'schema': 'verstro.tun-runtime/v1',
  'instance': instance,
  'revision': revision,
  'supported': true,
  'engine_running': true,
  'tun_created': true,
  'interface_up': up,
};
const ctx = ConnectionContext(
  configurationRevision: 1,
  networkEpoch: 1,
  accountEpoch: 1,
);

class PendingCore extends CoreHandlerInterface {
  final pending = <Completer<Object?>>[];
  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    final p = Completer<Object?>();
    pending.add(p);
    return await p.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

}

void main() {
  test('新增Action必须能通过真实JSON编码器', () {
    final encoded = jsonEncode(
      CoreMethodCall(
        id: 'synthetic',
        method: CoreMethod.coreTunRuntime,
      ),
    );
    expect(jsonDecode(encoded)['method'], 'core.tunRuntime');
  });
  test('新增回复必须能通过真实JSON解码器', () {
    final result = CoreMethodResponse.fromJson({
      'id': 'synthetic',
      'result': wire(),
    });
    expect(result.result, wire());
  });
  for (final changeInstance in [false, true]) {
    test(
      '第一次有效但UP为false的来源也必须绑定${changeInstance ? "instance" : "revision"}',
      () async {
        final a = ProbeAdapter(clockMilliseconds: () => 100, policy: null);
        final s = a.start(ctx);
        a.engineRunning(s);
        var value = wire(up: false);
        final source = TunRuntimeSource(
          adapter: a,
          read: () async => TunRuntimeSnapshot.parse(value),
        );
        addTearDown(source.dispose);
        expect(await source.refresh(s), false);
        value = changeInstance
            ? wire(instance: 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb')
            : wire(revision: '2');
        expect(await source.refresh(s), false, reason: '来源代已变，必须显式换session');
      },
    );
  }
  test('同一来源代从接口未UP到UP可以确认，不误当核心换代', () async {
    final a = ProbeAdapter(clockMilliseconds: () => 100, policy: null);
    final session = a.start(ctx);
    a.engineRunning(session);
    var value = wire(up: false);
    final source = TunRuntimeSource(
      adapter: a,
      read: () async => TunRuntimeSnapshot.parse(value),
    );
    addTearDown(source.dispose);
    expect(await source.refresh(session), isFalse);
    value = wire();
    expect(await source.refresh(session), isTrue);
  });
  test('真实query wrapper超时不能使source放行第二条未收口查询', () async {
    final a = ProbeAdapter(clockMilliseconds: () => 100, policy: null);
    final s = a.start(ctx);
    a.engineRunning(s);
    final core = PendingCore();
    final source = TunRuntimeSource(
      adapter: a,
      read: core.getTunRuntimeState,
      timeout: const Duration(seconds: 2),
    );
    addTearDown(() {
      source.dispose();
      for (final p in core.pending) {
        if (!p.isCompleted) p.complete(null);
      }
    });
    expect(await source.refresh(s), false);
    expect(await source.refresh(s), false);
    expect(
      core.pending.where((p) => !p.isCompleted).length,
      1,
      reason: '第一个RPC仍未返回，不能仅因包装Future超时放行',
    );
  });
}
