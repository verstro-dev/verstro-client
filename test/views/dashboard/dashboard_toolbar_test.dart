import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/verstro/connection/connection_monitor_provider.dart';
import 'package:fl_clash/verstro/connection/connection_status_card.dart';
import 'package:fl_clash/views/dashboard/dashboard.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

void main() {
  testWidgets('macOS opens a connection report from the dashboard toolbar', (
    tester,
  ) async {
    const size = Size(1400, 1000);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        tunRuntimeReaderProvider.overrideWithValue(() async => null),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = size;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('en'),
          child: DashboardView(platform: SupportPlatform.MacOS),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byTooltip('My Account'), findsNothing);
    final connection = find.byTooltip('Connection status');
    expect(connection, findsOneWidget);
    await tester.tap(connection);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(ConnectionStatusCard), findsOneWidget);
    expect(find.text('Not checking a connection'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
