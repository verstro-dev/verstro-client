import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/proxies/card.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

class _ObservedGroups extends Groups {
  _ObservedGroups(this.data);
  final List<Group> data;
  @override
  List<Group> build() => data;
}

const observed = <String, dynamic>{
  'schema': 'verstro.native-selection/v1',
  'serial': 7,
  'ready': true,
  'mode': 'global',
  'global': 'route',
  'primary': 'route',
  'selected': 'sg',
  'concreteLeaf': true,
};

void main() {
  Future<SemanticsData> pump(
    WidgetTester tester,
    Map<String, dynamic>? snapshot, {
    String groupName = 'route',
    String routeNow = 'sg',
    String intent = 'us',
  }) async {
    final data = ProxiesData.fromJson({
      'all': ['GLOBAL', 'route', 'other'],
      'selection': snapshot,
      'proxies': {
        'GLOBAL': {
          'name': 'GLOBAL',
          'type': 'Selector',
          'now': 'route',
          'all': ['route'],
          'hidden': false,
        },
        'route': {
          'name': 'route',
          'type': 'Selector',
          'now': routeNow,
          'all': ['sg', 'us'],
          'hidden': false,
        },
        'other': {
          'name': 'other',
          'type': 'Selector',
          'now': 'sg',
          'all': ['sg', 'us'],
          'hidden': false,
        },
        'sg': {'name': 'sg', 'type': 'Vless'},
        'us': {'name': 'us', 'type': 'Vless'},
      },
    });
    final groups = await tester.runAsync(
      () => toGroupsTask(
        ComputeGroupsState(
          proxiesData: data,
          sortType: ProxiesSortType.none,
          delayMap: {},
          selectedMap: {'route': intent, 'other': 'sg'},
          defaultTestUrl: 'https://test.invalid',
        ),
      ),
    );
    await tester.pumpWidget(
      TestApp(
        overrides: [
          groupsProvider.overrideWith(() => _ObservedGroups(groups!)),
          selectedMapProvider.overrideWithValue({
            'route': intent,
            'other': 'sg',
          }),
          currentProfileProvider.overrideWithValue(null),
          delayProvider(proxyName: 'sg', testUrl: null).overrideWithValue(10),
        ],
        child: Center(
          child: SizedBox(
            width: 300,
            height: 150,
            child: ProxyCard(
              groupName: groupName,
              testUrl: null,
              proxy: const Proxy(name: 'sg', type: 'Vless'),
              groupType: GroupType.Selector,
              type: ProxyCardType.standard,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    return tester
        .getSemantics(
          find
              .descendant(
                of: find.byType(ProxyCard),
                matching: find.byType(Semantics),
              )
              .first,
        )
        .getSemanticsData();
  }

  testWidgets(
    'real native snapshot reaches selected primary card without preference override',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final value = await pump(tester, observed);
        expect(value.flagsCollection.isSelected, ui.Tristate.isTrue);
        expect(
          value.identifier,
          equals(
            'verstro.native-selection.v1:7:8a84e406c08ac9594f47222406598f7598e15c55f8044b04813e28c9dee70976:88195283220112932b02b8aa03dc289106f478e998cadaeeea2e181f8aa1a01d',
          ),
        );
        expect(value.identifier, isNot(contains('route')));
        expect(value.identifier, isNot(contains('sg')));
      } finally {
        semantics.dispose();
      }
    },
  );

  for (final change in <Map<String, dynamic>?>[
    null,
    {...observed, 'schema': 'other'},
    {...observed, 'mode': 'rule'},
    {...observed, 'ready': false},
    {...observed, 'serial': 0},
    {...observed, 'serial': '7'},
    {...observed, 'global': 'other'},
    {...observed, 'primary': 'other'},
    {...observed, 'selected': 'us'},
    {...observed, 'concreteLeaf': false},
  ]) {
    testWidgets(
      'legacy, incomplete or mismatched native route has no witness: $change',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          expect((await pump(tester, change)).identifier, isEmpty);
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets('private actual listener receipt reaches real selected card', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final value = await pump(tester, {
        ...observed,
        'leafIdHash': 'a' * 64,
        'listener': {
          'schema': 'verstro.listener-proof/v1',
          'instance': 'b' * 32,
          'generation': 3,
          'uid': 10404,
          'port': 7890,
          'open': true,
          'phase': 'complete',
          'requestHash': 'c' * 64,
          'hopHash': 'a' * 64,
          'entries': 1,
          'dials': 1,
        },
      });
      expect(value.identifier, startsWith('verstro.native-selection.v2:7:'));
      expect(
        value.identifier,
        contains(':complete:${'c' * 64}:${'a' * 64}:1:1'),
      );
      expect(value.identifier, isNot(contains('route')));
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('v3 failed-handler audit reaches actual selected card', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final value = await pump(tester, {
        ...observed,
        'leafIdHash': 'a' * 64,
        'listener': {
          'schema': 'verstro.listener-proof/v2',
          'instance': 'b' * 32,
          'generation': 3,
          'uid': 10404,
          'port': 7890,
          'open': true,
          'phase': 'expired',
          'requestHash': 'c' * 64,
          'hopHash': '',
          'entries': 1,
          'dials': 1,
          'finished': true,
          'failureStage': 'dial',
          'failureKind': 'timeout',
        },
      });
      expect(value.flagsCollection.isSelected, ui.Tristate.isTrue);
      expect(value.identifier, startsWith('verstro.native-selection.v3:7:'));
      expect(
        value.identifier,
        endsWith(':expired:${'c' * 64}:0:1:1:1:dial:timeout'),
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('secondary UI selector cannot attest GLOBAL primary leaf', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final value = await pump(
        tester,
        {...observed, 'selected': 'us'},
        groupName: 'other',
        routeNow: 'us',
      );
      expect(value.flagsCollection.isSelected, ui.Tristate.isTrue);
      expect(value.identifier, isEmpty);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
    'offline preferences remain selectable without claiming native application',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final value = await pump(
          tester,
          {...observed, 'ready': false},
          routeNow: 'us',
          intent: 'sg',
        );
        expect(value.flagsCollection.isSelected, ui.Tristate.isTrue);
        expect(value.identifier, isEmpty);
      } finally {
        semantics.dispose();
      }
    },
  );
}
