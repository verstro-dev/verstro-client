import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the three outbound modes have localized Verstro labels', () {
    const labels = [
      (Locale('en'), ['Smart routing', 'Global proxy', 'Direct']),
      (Locale('zh', 'CN'), ['智能分流', '全局代理', '直连']),
    ];
    for (final (locale, expected) in labels) {
      loadAppLocalizations(locale);
      expect(Mode.values.map((mode) => mode.label), expected);
    }
  });
}
