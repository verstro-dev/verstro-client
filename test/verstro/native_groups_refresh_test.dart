import 'dart:async';

import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/verstro/profile_session.dart';
import 'package:fl_clash/verstro/native_groups_refresh.dart';
import 'package:flutter_test/flutter_test.dart';

const old = Group(
  name: 'route',
  type: GroupType.Selector,
  now: 'sg',
  nativeSelection: {'serial': 1},
);
const fresh = Group(
  name: 'route',
  type: GroupType.Selector,
  now: 'us',
  nativeSelection: {'serial': 3},
);

void main() {
  for (final order in ['before-start', 'after-success', 'after-failure']) {
    test('scheduled refresh fences old response $order', () async {
      final refresh = NativeGroupsRefresh();
      var state = [old];
      final pending = Completer<List<Group>>();
      Future<void> Function() schedule(Future<List<Group>> Function() read) =>
          refresh.schedule(
            isCurrent: () => true,
            read: read,
            invalidate: () => state = state
                .map((g) => g.copyWith(nativeSelection: null))
                .toList(),
            publish: (value) => state = value,
            onError: (_) {},
          );
      final a = schedule(() => pending.future)();
      final b = schedule(() async {
        if (order == 'after-failure') throw StateError('fixture');
        return [fresh];
      });
      expect(state.single.nativeSelection, isNull);
      expect(state.single.now, 'sg');
      if (order != 'before-start') await b();
      pending.complete([old]);
      await a;
      if (order == 'after-success') {
        expect(state.single.nativeSelection?['serial'], 3);
      } else {
        expect(state.single.nativeSelection, isNull);
      }
      if (order == 'before-start') {
        await b();
        expect(state.single.nativeSelection?['serial'], 3);
      }
    });
  }

  test(
    'changed session or profile prevents publishing its old result',
    () async {
      final refresh = NativeGroupsRefresh();
      final pending = Completer<List<Group>>();
      var current = true;
      var published = false;
      final task = refresh.schedule(
        isCurrent: () => current,
        read: () => pending.future,
        invalidate: () {},
        publish: (_) => published = true,
        onError: (_) => fail('stale error'),
      )();
      current = false;
      pending.complete([fresh]);
      await task;
      expect(published, false);
    },
  );
  for (final initial in <int?>[null, 1]) {
    for (final changeOwner in [false, true]) {
      test('read group owner $initial changed=$changeOwner', () async {
        final session = ProfileSession();
        var account = initial;
        final current = captureNativeGroupsRead(
          session: session,
          ownerCurrent: () => true,
          accountId: () => account,
          profileId: () => 4,
        );
        final pending = Completer<List<Group>>();
        var published = false;
        final task = NativeGroupsRefresh().schedule(
          isCurrent: current,
          read: () => pending.future,
          invalidate: () {},
          publish: (_) => published = true,
          onError: (_) => fail('unexpected read error'),
        )();
        if (changeOwner) account = 2;
        pending.complete([fresh]);
        await task;
        expect(published, !changeOwner);
      });
    }
  }
}
