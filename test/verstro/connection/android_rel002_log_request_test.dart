import 'dart:async';

import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:flutter_test/flutter_test.dart';

class _LogCore extends CoreHandlerInterface {
  _LogCore({bool ready = true}) {
    if (ready) finishConnecting();
  }

  final _connected = Completer<void>();
  final requests = <({CoreMethod method, Object? arguments})>[];

  void finishConnecting() => _connected.complete();

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    await _connected.future;
    requests.add((method: method, arguments: arguments));
    return switch (method) {
      CoreMethod.logStartScoped || CoreMethod.logStopScoped => true,
      CoreMethod.logStart || CoreMethod.logStop => null,
      _ => throw StateError('Unexpected ${method.wireName} call'),
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('pending readiness cannot move the original deadline', () async {
    final core = _LogCore(ready: false);
    final pending = core.startLog(
      androidRel002Window: const Duration(milliseconds: 1),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(core.requests, isEmpty);
    final beforeReady = DateTime.now().millisecondsSinceEpoch;
    core.finishConnecting();
    await pending;
    final request = core.requests.single;
    expect(request.method, CoreMethod.logStartScoped);
    final arguments = request.arguments as Map<String, Object?>;
    expect(arguments['deadline_unix_ms'], lessThanOrEqualTo(beforeReady));
  });
  test(
    'private stop fences pending subscription with the same fixed scope',
    () async {
      final core = _LogCore();
      await CoreController.scoped(core).stopLog(androidRel002: true);
      final request = core.requests.single;
      expect(request.method, CoreMethod.logStopScoped);
      expect(request.arguments, {'scope': 'verstro.android-rel002.info/v1'});
    },
  );
  test('ordinary stop preserves the legacy null payload', () async {
    final core = _LogCore();
    await core.stopLog();
    expect(core.requests.single, (method: CoreMethod.logStop, arguments: null));
  });

  test('ordinary log subscriptions preserve the legacy null payload', () async {
    final core = _LogCore();
    await core.startLog();
    expect(core.requests.single, (
      method: CoreMethod.logStart,
      arguments: null,
    ));
  });
  test('private log subscription carries its exact remaining window', () async {
    final core = _LogCore();
    await core.startLog(
      androidRel002Window: const Duration(minutes: 9, seconds: 48),
    );
    final request = core.requests.single;
    expect(request.method, CoreMethod.logStartScoped);
    final arguments = request.arguments as Map<String, Object?>;
    expect(arguments['deadline_unix_ms'], isA<int>());
    expect(arguments['scope'], 'verstro.android-rel002.info/v1');
    expect(arguments['remaining_ms'], 588000);
  });
  test(
    'controller forwards the private remaining window instead of normal logging',
    () async {
      final core = _LogCore();
      await CoreController.scoped(
        core,
      ).startLog(androidRel002Window: const Duration(seconds: 25));
      final request = core.requests.single;
      expect(request.method, CoreMethod.logStartScoped);
      final arguments = request.arguments as Map<String, Object?>;
      expect(arguments['scope'], 'verstro.android-rel002.info/v1');
      expect(arguments['remaining_ms'], 25000);
      expect(arguments['deadline_unix_ms'], isA<int>());
    },
  );
  test(
    'invalid private windows never fall back to a normal log subscription',
    () async {
      final core = _LogCore();
      for (final duration in [
        Duration.zero,
        const Duration(seconds: -1),
        const Duration(minutes: 10, microseconds: 1),
      ]) {
        await core.startLog(androidRel002Window: duration);
      }
      expect(core.requests, isEmpty);
    },
  );
}
