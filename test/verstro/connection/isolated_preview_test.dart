import 'dart:io';

import 'package:fl_clash/verstro/connection/isolated_preview_main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('隔离预览中隧道已确认仍不宣称服务端首连', (tester) async {
    await tester.pumpWidget(const IsolatedConnectionPreview());

    expect(find.text('已检测到隧道'), findsOneWidget);
    expect(find.text('尚未验证首连'), findsOneWidget);
    expect(find.text('服务端已记录这个账户的首连'), findsNothing);
    expect(find.textContaining('模拟隧道状态'), findsOneWidget);
  });

  testWidgets('隔离预览的重试按钮只提示，不发起连接', (tester) async {
    await tester.pumpWidget(const IsolatedConnectionPreview());
    await tester.tap(find.text('重新检查状态'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('隔离预览不会执行连接检查'), findsOneWidget);
  });

  test('预览入口不依赖生产初始化、核心或账户入口', () {
    final source = File(
      'lib/verstro/connection/isolated_preview_main.dart',
    ).readAsStringSync();
    final imports = RegExp(
      r"^import '([^']+)';",
      multiLine: true,
    ).allMatches(source).map((match) => match.group(1)).toSet();
    expect(imports, {
      'package:flutter/material.dart',
      'connection_status_card.dart',
      'connection_truth.dart',
      'first_connection_client.dart',
    });
    for (final forbidden in [
      'globalState',
      'coreController',
      'backendApiProvider',
      'tokenStorageProvider',
      'SharedPreferences',
      'Application(',
      'VerstroGate(',
    ]) {
      expect(source, isNot(contains(forbidden)));
    }
  });
}
