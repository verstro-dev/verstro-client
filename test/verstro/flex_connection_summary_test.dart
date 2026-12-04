import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:fl_clash/verstro/api/flex_local_models.dart';
import 'package:fl_clash/verstro/providers/flex_local_provider.dart';
import 'package:fl_clash/verstro/api/account_entitlement_models.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fl_clash/verstro/api/api_models.dart';
import 'package:fl_clash/verstro/widgets/current_account_service_card.dart';
import 'package:fl_clash/verstro/providers/orders_provider.dart';
import 'package:fl_clash/verstro/providers/auth_provider.dart';
import 'package:fl_clash/verstro/providers/account_entitlements_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/test_auth.dart';

Map<String, dynamic> summary() => {
  'has_subscription': true,
  'current_plan_id': 'flex-100gib',
  'is_expired': false,
  'commercial_validity': {'mode': 'until_exhausted', 'expires_at': null},
  'subscription_url':
      'https://verstro.example.test/api/billing/sub/v2/flex_${'a' * 48}',
  'flex_service_state': 'recorded_ready',
  'flex_recorded_balance': {
    'effective_quota_bytes': '107374182400',
    'consumed_bytes': '10737418240',
    'reserved_bytes': '10737418240',
    'available_bytes': '85899345920',
    'as_of': '2026-10-19T00:00:00Z',
  },
};

class EmptyFlexEntitlements extends AccountEntitlementsNotifier {
  @override
  Future<AccountEntitlements?> build() async => null;
}

void main() {
  test('App余额向下显示二进制单位，保留大整数原字节', () {
    final values = {
      '0': '0 B',
      '1023': '1023 B',
      '1024': '1 KiB',
      '1536': '1.5 KiB',
      '1073741823': '1023.999 MiB',
      '107320482867': '99.949 GiB',
      '53699533': '51.211 MiB',
      '9007199254740993': '8388608 GiB',
    };
    for (final entry in values.entries) {
      expect(flexLocalBytes(BigInt.parse(entry.key)), entry.value);
    }
    expect(
      flexLocalExactBytes(BigInt.parse('9007199254740993')),
      '9,007,199,254,740,993 B',
    );
  });
  testWidgets('实际余额窄屏可展开完整字节，未知不保留旧数字', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final raw = summary();
    raw['flex_recorded_balance'] = {
      'effective_quota_bytes': '107374182400',
      'consumed_bytes': '53699533',
      'reserved_bytes': '0',
      'available_bytes': '107320482867',
      'as_of': '2026-10-25T10:09:51Z',
    };
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        home: Scaffold(
          body: FlexConnectionCard(
            summary: SubscriptionDto.fromJson(raw).flexConnection,
          ),
        ),
      ),
    );
    expect(find.textContaining('99.949 GiB'), findsOneWidget);
    expect(find.textContaining('51.211 MiB'), findsOneWidget);
    expect(find.textContaining('107,320,482,867 B'), findsNothing);
    await tester.tap(find.text('Exact usage (bytes)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('107,320,482,867 B'), findsOneWidget);
    expect(find.textContaining('53,699,533 B'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(raw['flex_recorded_balance']['available_bytes'], '107320482867');
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        home: Scaffold(body: FlexConnectionCard(summary: null)),
      ),
    );
    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.textContaining('99.949'), findsNothing);
    expect(find.textContaining('0 B'), findsNothing);
  });
  test('Flex商业期限不取技术租约，严格校验链接与余额', () {
    final dto = SubscriptionDto.fromJson(summary());
    expect(dto.periodExpiresAt, isNull);
    expect(
      dto.flexConnection!.balance!.available,
      BigInt.from(80) * BigInt.from(1024).pow(3),
    );
    for (final mutate in <void Function(Map<String, dynamic>)>[
      (q) => q['period_expires_at'] = '2026-10-20T00:00:00Z',
      (q) => q['commercial_validity']['expires_at'] = '2026-10-20T00:00:00Z',
      (q) => q['flex_service_state'] = 'connected',
      (q) => q['subscription_url'] = 'https://native.example.test/secret',
      (q) => q['flex_recorded_balance']['available_bytes'] = '0',
    ]) {
      final q = summary();
      mutate(q);
      expect(() => SubscriptionDto.fromJson(q), throwsFormatException);
    }
    final waiting = summary()
      ..['has_subscription'] = false
      ..['subscription_url'] = null
      ..['flex_service_state'] = 'awaiting_acceptance'
      ..['flex_recorded_balance'] = null;
    expect(
      SubscriptionDto.fromJson(waiting).flexConnection!.state,
      'awaiting_acceptance',
    );
  });
  for (final locale in [
    const Locale('zh', 'CN'),
    const Locale('en'),
    const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ]) {
    testWidgets('Flex三语展示记录不称连接成功 $locale', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: [locale],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: FlexConnectionCard(
              summary: SubscriptionDto.fromJson(summary()).flexConnection,
            ),
          ),
        ),
      );
      expect(find.textContaining('80 GiB'), findsOneWidget);
      expect(
        find.textContaining(
          locale.languageCode == 'en'
              ? 'Connection details ready'
              : locale.scriptCode == 'Hant'
              ? '連線資料已就緒'
              : '连接资料已就绪',
        ),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsNothing);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('en'),
          supportedLocales: [Locale('en')],
          home: Scaffold(body: FlexConnectionCard(summary: null)),
        ),
      );
      expect(find.textContaining('80 GiB'), findsNothing);
    });
  }
  testWidgets('账户切换和退出撤销Flex旧余额与迟到响应', (tester) async {
    final pending = Completer<SubscriptionDto>();
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(TestAuth.new),
        accountEntitlementsProvider.overrideWith(EmptyFlexEntitlements.new),
        flexAccountHistorySourceProvider.overrideWithValue(
          (_, _) async => null,
        ),
        subscriptionProvider.overrideWith((ref) {
          final auth = ref.watch(authNotifierProvider);
          return auth.value?.user?.id == 1
              ? Future.value(SubscriptionDto.fromJson(summary()))
              : pending.future;
        }),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authNotifierProvider.future);
    await container.read(subscriptionProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: CurrentAccountServiceCard()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('80 GiB'), findsOneWidget);
    final auth = container.read(authNotifierProvider.notifier) as TestAuth;
    auth.switchUser(2);
    await tester.pump();
    expect(find.textContaining('80 GiB'), findsNothing);
    auth.logoutForTest();
    pending.complete(SubscriptionDto.fromJson(summary()));
    await tester.pumpAndSettle();
    expect(find.textContaining('80 GiB'), findsNothing);
  });
  testWidgets('普通Flex账户恢复分页撤旧值，较早迟到响应不覆盖近期页', (tester) async {
    final sample =
        jsonDecode(
              File(
                'test/verstro/support/flex_local_snapshot.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    Map<String, dynamic> row(String id) => {
      'order_id': id,
      'status': 'finished',
      'payable': false,
      'final_amount_cents': 997,
      'quote': {...sample['quote'], 'product_id': 'flex-100gib'},
      'grant_id': '1',
      'acceptance_state': 'active',
      'unaccepted_refund_state': null,
      'accepted_refund_states': ['cutoff_unknown'],
      'incoming_return_states': ['completed', 'payout_unknown'],
      'payment_review_required': true,
    };
    FlexLocalOrdersPage? page() => FlexLocalOrdersPage.parse({
      'schema_version': 1,
      'as_of': '2026-10-19T00:00:00Z',
      'next_after_id': '7',
      'orders': List.generate(20, (i) => row('${26 - i}')),
    });
    final late = Completer<FlexLocalOrdersPage?>();
    bool Function()? oldCurrent;
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(TestAuth.new),
        subscriptionProvider.overrideWith(
          (_) async => SubscriptionDto.fromJson(summary()),
        ),
        flexAccountHistorySourceProvider.overrideWithValue((after, current) {
          if (after != null) {
            oldCurrent = current;
            return late.future;
          }
          return Future.value(page());
        }),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authNotifierProvider.future);
    await container.read(subscriptionProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('zh', 'CN'),
          supportedLocales: [Locale('zh', 'CN')],
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: SingleChildScrollView(child: CurrentAccountServiceCard()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('订单 #26'), findsOneWidget);
    expect(find.textContaining('消费截止结果未知'), findsNWidgets(20));
    final older = find.byKey(const ValueKey('flex-orders-older'));
    await tester.ensureVisible(older);
    await tester.tap(older);
    await tester.pumpAndSettle();
    expect(find.textContaining('订单 #26'), findsNothing);
    final recent = find.byKey(const ValueKey('flex-orders-recent'));
    await tester.ensureVisible(recent);
    await tester.tap(recent);
    await tester.pumpAndSettle();
    expect(oldCurrent!(), false);
    expect(find.textContaining('订单 #26'), findsOneWidget);
    late.complete(null);
    await tester.pumpAndSettle();
    expect(find.textContaining('订单 #26'), findsOneWidget);
  });
}
