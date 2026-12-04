import 'dart:async';

import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

class _PendingConfigCore extends CoreHandlerInterface {
  final configured = Completer<void>();

  @override
  Future<void> setupConfig(SetupParams params) => configured.future;

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const params = SetupParams(
  selectedMap: {},
  options: CoreOptions(testUrl: 'https://test.invalid'),
);

void main() {
  test('an empty read response cannot become a successful source', () async {
    await expectLater(_PendingConfigCore().readConfig('unused'), throwsA(isA<CoreMethodException>()));
  });

  test('VPN start waits for successful native profile application', () async {
    final core = _PendingConfigCore();
    var started = false;
    final result = CoreController.scoped(core).setupConfig(
      params: params,
      preloadInvoke: () async { started = true; },
    );
    await Future<void>.delayed(Duration.zero);
    expect(started, false);
    core.configured.complete();
    await result;
    expect(started, true);
  });

  test('a rejected native profile cannot start the retained profile', () async {
    final core = _PendingConfigCore();
    var started = false;
    final result = CoreController.scoped(core).setupConfig(
      params: params,
      preloadInvoke: () async { started = true; },
    );
    core.configured.completeError(const CoreMethodException(code: 'config_rejected', message: 'invalid profile'));
    await expectLater(result, throwsA(isA<CoreMethodException>()));
    expect(started, false);
  });

  test('setup completion includes the asynchronous VPN start callback', () async {
    final core = _PendingConfigCore();
    final started = Completer<void>();
    var complete = false;
    final result = CoreController.scoped(core)
        .setupConfig(params: params, preloadInvoke: () => started.future)
        .then((_) => complete = true);
    core.configured.complete();
    await Future<void>.delayed(Duration.zero);
    expect(complete, false);
    started.complete();
    expect(await result, true);
  });
}
