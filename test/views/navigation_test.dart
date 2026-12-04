import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/dashboard.dart';
import 'package:fl_clash/views/dashboard/widgets/network_takeover.dart';
import 'package:fl_clash/views/dashboard/widgets/service_status.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

void main() {
  testWidgets('no navigation view carries a global key of its own', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (value) {
          context = value;
          return const SizedBox();
        },
      ),
    );

    final items = navigation.getItems(openLogs: true, hasProxies: true);

    for (final item in items) {
      expect(item.builder(context).key, isNot(isA<GlobalKey>()));
    }
  });

  List<PageLabel> labelsFor(
    NavigationItemMode mode, {
    bool capturing = false,
  }) => [
    for (final item in navigation.getItems(
      openLogs: true,
      hasProxies: true,
      capturing: capturing,
    ))
      if (item.modes.contains(mode)) item.label,
  ];

  test('the desktop sidebar keeps connections right after proxies', () {
    for (final capturing in [false, true]) {
      expect(labelsFor(NavigationItemMode.desktop, capturing: capturing), [
        PageLabel.dashboard,
        PageLabel.proxies,
        PageLabel.requests,
        PageLabel.profiles,
        PageLabel.tools,
        PageLabel.account,
      ]);
    }
  });

  test('logs open from the tools list alone', () {
    for (final mode in NavigationItemMode.values) {
      expect(
        labelsFor(mode).contains(PageLabel.logs),
        mode == NavigationItemMode.more,
        reason: '$mode',
      );
    }
  });

  test('account is a primary destination on mobile and desktop', () {
    for (final mode in NavigationItemMode.values) {
      expect(
        labelsFor(mode).contains(PageLabel.account),
        mode == NavigationItemMode.desktop || mode == NavigationItemMode.mobile,
        reason: '$mode',
      );
    }
  });

  for (final platform in [SupportPlatform.Android, SupportPlatform.iOS]) {
    testWidgets('the $platform dashboard keeps its VPN controls', (
      tester,
    ) async {
      const size = Size(390, 844);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [profilesProvider.overrideWith(TestProfiles.new)],
      );
      addTearDown(container.dispose);
      globalState.container = container;
      container.read(viewSizeProvider.notifier).value = size;
      container
          .read(appSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              dashboardWidgets: [
                DashboardWidget.vpnButton,
                DashboardWidget.networkTakeover,
                if (platform == SupportPlatform.iOS)
                  DashboardWidget.serviceStatus,
              ],
            ),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(child: DashboardView(platform: platform)),
        ),
      );
      await tester.pump();
      expect(find.byTooltip('My Account'), findsNothing);
      expect(find.byType(VpnCard), findsOneWidget);
      expect(find.byType(NetworkTakeoverCard), findsNothing);
      if (platform == SupportPlatform.iOS) {
        expect(find.byType(ServiceStatusCard), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }

  test('requests leaves the tools list for the mobile bar only while HTTP '
      'is captured', () {
    expect(labelsFor(NavigationItemMode.mobile), [
      PageLabel.dashboard,
      PageLabel.proxies,
      PageLabel.profiles,
      PageLabel.tools,
      PageLabel.account,
    ]);
    expect(
      labelsFor(NavigationItemMode.moreFull),
      contains(PageLabel.requests),
    );

    expect(labelsFor(NavigationItemMode.mobile, capturing: true), [
      PageLabel.dashboard,
      PageLabel.proxies,
      PageLabel.requests,
      PageLabel.profiles,
      PageLabel.tools,
      PageLabel.account,
    ]);
    expect(
      labelsFor(NavigationItemMode.moreFull, capturing: true),
      isNot(contains(PageLabel.requests)),
    );
  });
}
