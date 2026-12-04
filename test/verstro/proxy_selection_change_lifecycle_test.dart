import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/verstro/native_groups_refresh.dart';
import 'package:fl_clash/verstro/profile_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_profiles.dart';

class _PendingTransport extends CoreHandlerInterface {
  final submitted = Completer<void>();
  final reply = Completer<Object?>();
  final calls = <CoreMethod>[];

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    calls.add(method);
    switch (method) {
      case CoreMethod.proxySelect:
        expect(arguments, {'group-name': 'route', 'proxy-name': 'sg'});
        submitted.complete();
        return reply.future;
      case CoreMethod.connectionCloseAll:
      case CoreMethod.connectionReset:
      case CoreMethod.coreTunRuntime:
        return null;
      default:
        fail('Unexpected core method $method');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an already unmounted groups owner never reads disposed refs', () {
    final current = captureNativeGroupsRead(
      session: ProfileSession(),
      ownerCurrent: () => false,
      accountId: () => throw StateError('disposed account ref'),
      profileId: () => throw StateError('disposed profile ref'),
    );
    expect(current(), false);
  });

  for (final (label, reply, accepted) in <(String, Object?, bool)>[
    ('missing', null, false),
    ('rejected', {'message': 'Not found group', 'changed': false}, false),
    ('accepted', {'message': '', 'changed': true}, true),
  ]) {
    for (final owner in ['current', 'switched', 'disposed']) {
      test(
        'the $label ACK is fenced when the profile owner is $owner',
        () async {
          final transport = _PendingTransport();
          final first = Profile.normal(
            label: 'First',
          ).copyWith(selectedMap: {'route': 'us'});
          final second = Profile.normal(
            label: 'Second',
          ).copyWith(selectedMap: {'route': 'jp'});
          final container = ProviderContainer(
            overrides: [
              profilesProvider.overrideWith(
                () => TestProfiles([first, second]),
              ),
              coreHandlerProvider.overrideWithValue(
                CoreController.scoped(transport),
              ),
            ],
          );
          globalState.container = container;
          if (owner != 'disposed') addTearDown(container.dispose);
          addTearDown(() => debouncer.cancel(FunctionTag.updateGroups));
          container.read(currentProfileIdProvider.notifier).value = first.id;
          final task = container
              .read(proxiesActionProvider.notifier)
              .changeProxy(groupName: 'route', proxyName: 'sg');
          await transport.submitted.future;
          if (owner == 'disposed') container.dispose();
          if (owner == 'switched') {
            container.read(currentProfileIdProvider.notifier).value = second.id;
          }
          transport.reply.complete(reply);
          await task;

          final resets = transport.calls.where(
            (method) =>
                method == CoreMethod.connectionCloseAll ||
                method == CoreMethod.connectionReset,
          );
          expect(resets, hasLength(owner == 'current' && accepted ? 1 : 0));
          if (owner != 'disposed') {
            expect(container.read(currentProfileProvider)?.selectedMap, {
              'route': owner == 'switched'
                  ? 'jp'
                  : accepted
                  ? 'sg'
                  : 'us',
            });
          }
        },
      );
    }
  }
}
