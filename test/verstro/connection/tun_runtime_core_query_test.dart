import 'dart:async';

import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:flutter_test/flutter_test.dart';

// 只替换RPC出口，不创建CoreService/CoreLib、不连接socket或启动核心。
final class _FakeCore extends CoreHandlerInterface {
  int calls = 0;
  Object? response;
  bool fail = false;
  Completer<Object?>? pending;

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    calls++;
    expect(method, CoreMethod.coreTunRuntime);
    expect(arguments, isNull);
    expect(timeout, isNull); // 结果截止由包装层处理，底层不得提前伪收口。
    if (fail) throw StateError('synthetic_rpc_failure');
    return pending != null ? await pending!.future : response;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

}

void main() {
  test('真实query wrapper消费固定wire合同，不携带入参', () async {
    final core = _FakeCore();
    core.response = {
      'schema': 'verstro.tun-runtime/v1',
      'instance': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
      'revision': '3',
      'supported': true,
      'engine_running': true,
      'tun_created': true,
      'interface_up': true,
    };
    final result = await core.getTunRuntimeState();
    expect(result?.confirmed, isTrue);
    expect(result?.revision, '3');
    expect(core.calls, 1);
  });
  test('旧核心null、旧bool与坏包均降级未知', () async {
    final core = _FakeCore();
    for (final response in [null, true, 'raw_failure', <String, Object>{}]) {
      core.response = response;
      expect(await core.getTunRuntimeState(), isNull);
    }
    expect(core.calls, 4);
  });
  test('RPC错误不外传原始异常', () async {
    final core = _FakeCore()
      ..fail = true;
    expect(await core.getTunRuntimeState(), isNull);
  });
  testWidgets('旧核心不响应一秒截止，迟到错误被收口', (tester) async {
    final core = _FakeCore()
      ..pending = Completer<Object?>();
    final result = core.getTunRuntimeState();
    await tester.pump(const Duration(seconds: 1));
    expect(await result, isNull);
    core.pending!.completeError(StateError('synthetic_late_failure'));
    await tester.pump();
    expect(core.calls, 1);
  });
}
