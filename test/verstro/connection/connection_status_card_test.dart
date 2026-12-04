import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/connection/connection_monitor.dart';
import 'package:fl_clash/verstro/connection/connection_status_card.dart';
import 'package:fl_clash/verstro/connection/tun_runtime_source.dart';

void main() {
  const fontPath = String.fromEnvironment('CONNECTION_SCREENSHOT_FONT');
  setUpAll(() async {
    if (fontPath.isNotEmpty) {
      final loader = FontLoader('ConnectionReview');
      loader.addFont(File(fontPath).readAsBytes().then(ByteData.sublistView));
      await loader.load();
    }
  });
  for (final locale in [
    const Locale('zh', 'CN'),
    const Locale('zh', 'TW'),
    const Locale('en'),
  ]) {
    testWidgets('状态卡三语与窄屏大字无溢出 $locale', (tester) async {
      var retries = 0;
      final m = ConnectionMonitor(
        clock: () => 100,
        read: () async => TunRuntimeSnapshot.parse({
          'schema': 'verstro.tun-runtime/v1',
          'instance': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
          'revision': '1',
          'supported': true,
          'engine_running': true,
          'tun_created': true,
          'interface_up': true,
        }),
      );
      addTearDown(m.dispose);
      m.start();
      await m.refresh();
      await tester.binding.setSurfaceSize(const Size(320, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            fontFamily: fontPath.isEmpty ? null : 'ConnectionReview',
          ),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: SingleChildScrollView(
                child: RepaintBoundary(
                  child: ConnectionStatusCard(
                    snapshot: m.snapshot,
                    foreground: true,
                    locale: locale,
                    onRetry: () {
                      retries++;
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      const screenshotDirectory = String.fromEnvironment(
        'CONNECTION_SCREENSHOT_DIR',
      );
      if (screenshotDirectory.isNotEmpty) {
        await expectLater(
          find.byType(ConnectionStatusCard),
          matchesGoldenFile('$screenshotDirectory/status-$locale.png'),
        );
      }

      expect(find.byType(OutlinedButton), findsOneWidget);
      await tester.ensureVisible(find.byType(OutlinedButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(OutlinedButton));
      expect(retries, 1);
      final semantics = tester.ensureSemantics();

      expect(
        find.bySemanticsLabel(
          RegExp(
            locale.languageCode == 'en' ? 'Connection status' : '連線狀態|连接状态',
          ),
        ),
        findsWidgets,
      );
      semantics.dispose();
    });
  }
  testWidgets('未连接不能点击重试，后台不宣称验证通过', (tester) async {
    final m = ConnectionMonitor(clock: () => 100, read: () async => null);
    addTearDown(m.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionStatusCard(
          snapshot: m.snapshot,
          foreground: false,
          locale: const Locale('en'),
          onRetry: () {},
        ),
      ),
    );
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
    expect(find.textContaining('verified successfully'), findsNothing);
  });
}
