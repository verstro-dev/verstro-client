import 'dart:ui' as ui;

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/proxies/card.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  Future<void> pump(WidgetTester tester, String selected) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      TestApp(
        overrides: [
          selectedProxyNameProvider('线路').overrideWithValue(selected),
          currentProfileProvider.overrideWithValue(null),
          delayProvider(
            proxyName: 'sgp-1-reality',
            testUrl: null,
          ).overrideWithValue(10),
        ],
        child: const Center(
          child: SizedBox(
            width: 300,
            height: 150,
            child: ProxyCard(
              groupName: '线路',
              testUrl: null,
              proxy: Proxy(name: 'sgp-1-reality', type: 'Vless'),
              groupType: GroupType.Selector,
              type: ProxyCardType.standard,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('真实线路卡导出选中语义，随已有选择状态更新', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await pump(tester, 'sgp-1-reality');
      final selected = tester
          .getSemantics(
            find
                .descendant(
                  of: find.byType(ProxyCard),
                  matching: find.byType(Semantics),
                )
                .first,
          )
          .getSemanticsData();
      expect(selected.flagsCollection.isSelected, ui.Tristate.isTrue);
      expect(
        find.textContaining('sgp-1-reality', findRichText: true),
        findsOneWidget,
      );
      await pump(tester, 'us-buyvm-1-reality');
      expect(
        tester
            .getSemantics(
              find
                  .descendant(
                    of: find.byType(ProxyCard),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        ui.Tristate.isFalse,
      );
    } finally {
      handle.dispose();
    }
  });
}
