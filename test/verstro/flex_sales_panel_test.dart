import 'package:fl_clash/common/app_localizations.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:fl_clash/verstro/api/api_models.dart';
import 'package:fl_clash/verstro/api/api_exceptions.dart';
import 'package:fl_clash/verstro/api/backend_api.dart';
import 'package:fl_clash/verstro/api/token_storage.dart';
import 'package:fl_clash/verstro/api/flex_sales_models.dart';
import 'package:fl_clash/verstro/api/flex_local_models.dart';
import 'package:fl_clash/verstro/providers/auth_provider.dart';
import 'package:fl_clash/verstro/providers/backend_api_provider.dart';
import 'package:fl_clash/verstro/providers/orders_provider.dart';
import 'package:fl_clash/verstro/widgets/flex_sales_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/test_auth.dart';
import 'package:fl_clash/verstro/pages/plan_picker_page.dart';

// Public mainnet USDT contract; never a credential.
const tronUSDTContract = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t';

Map<String, dynamic> salesOffer() {
  final q =
      (jsonDecode(
                File(
                  'test/verstro/support/flex_local_snapshot.json',
                ).readAsStringSync(),
              )['quote']
              as Map)
          .cast<String, dynamic>();
  final n = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  q['product_id'] = 'flex-100gib';
  q['issued_at'] = n - 1;
  q['expires_at'] = n + 59;
  return {
    'schema_version': 1,
    'candidate': q,
    'approval_id': '1',
    'sale_hash': 'a' * 64,
    'expires_at': n + 30,
    'terms_version': 'isolated-terms',
    'terms_hash': 'b' * 64,
    'terms_url': 'https://verstro.com/terms',
    'registered_device_mode': 'no_numeric_limit',
    'concurrent_session_mode': 'no_numeric_limit',
  };
}

FlexPaymentDetail invoice() => FlexPaymentDetail.parse({
  'order_id': '1',
  'payment_available': true,
  'payment_review_required': false,
  'grant_id': null,
  'acceptance_state': null,
  'unaccepted_refund_state': null,
  'accepted_refund_states': [],
  'incoming_return_states': [],
  'status': 'waiting',
  'payable': true,
  'final_amount_cents': 997,
  'quote': salesOffer()['candidate'],
  'payment': {
    'schema_version': 1,
    'approval_id': '1',
    'sale_hash': 'a' * 64,
    'terms_hash': 'b' * 64,
    'terms_version': 'isolated-terms',
    'terms_url': 'https://verstro.com/terms',
    'network': 'tron-mainnet',
    'token_contract': tronUSDTContract,
    'deposit_address': 'TJRabPrwbZy45sbavfcjinPJC18kjpRTv8',
    'amount_micros': '9970000',
    'received_micros': '8970000',
    'remaining_micros': '1000000',
    'expires_at': DateTime.now()
        .add(const Duration(minutes: 4))
        .toIso8601String(),
    'payable': true,
  },
}, DateTime.now())!;

class SalesAPI extends BackendApi {
  SalesAPI(TokenStorage token)
    : super(baseUrl: 'https://api.example.test/api/billing', token: token);
  final List<Map<String, dynamic>> attempts = [];
  int subscriptionReads = 0, historyReads = 0;
  @override
  Future<SubscriptionDto> getSubscription() async {
    subscriptionReads++;
    return summary();
  }

  bool fail = true;
  bool rejectQuote = false;
  bool closed = false, historyFails = false;
  final detailReads = <String>[];
  Completer<FlexPaymentDetail?>? delayed;
  @override
  Future<FlexSaleOffer?> getFlexOffer({
    required bool Function() current,
  }) async => closed ? null : FlexSaleOffer.parse(salesOffer(), DateTime.now());
  @override
  Future<FlexLocalOrdersPage?> getFlexOrderHistory({
    String? afterID,
    bool Function()? current,
  }) async {
    historyReads++;
    if (historyFails) {
      throw const NetworkException('synthetic unavailable history');
    }
    return FlexLocalOrdersPage.parse({
      'schema_version': 1,
      'as_of': DateTime.now().toIso8601String(),
      'orders': [],
      'next_after_id': null,
    });
  }

  @override
  Future<FlexPaymentDetail?> createFlexPurchase(
    Map<String, dynamic> body, {
    required bool Function() current,
  }) async {
    attempts.add(Map.of(body));
    if (delayed != null) return delayed!.future;
    if (rejectQuote) {
      rejectQuote = false;
      throw const ConflictException('flex_direct_quote_changed', 'changed');
    }
    if (fail) throw const NetworkException('synthetic unknown');
    return invoice();
  }

  @override
  Future<FlexPaymentDetail?> getFlexPayment(
    String id, {
    required bool Function() current,
  }) async {
    detailReads.add(id);
    return invoice();
  }
}

SubscriptionDto summary() => SubscriptionDto.fromJson({
  'has_subscription': true,
  'current_plan_id': 'flex-100gib',
  'is_expired': false,
  'commercial_validity': {'mode': 'until_exhausted', 'expires_at': null},
  'flex_service_state': 'awaiting_payment',
  'flex_recorded_balance': null,
});
Widget surface(SalesAPI api, {ProviderContainer? container}) {
  final child = MaterialApp(
    home: const Scaffold(body: FlexSalesPanel(enabled: true)),
  );
  return container != null
      ? UncontrolledProviderScope(container: container, child: child)
      : ProviderScope(
          overrides: [
            authNotifierProvider.overrideWith(TestAuth.new),
            backendApiProvider.overrideWith((ref) async => api),
            subscriptionProvider.overrideWith((ref) async => summary()),
          ],
          child: child,
        );
}

Future<void> confirm(WidgetTester t) async {
  await t.ensureVisible(find.byType(CheckboxListTile));
  await t.tap(find.byType(CheckboxListTile));
  await t.pump();
  await t.ensureVisible(find.byType(FilledButton));
  await t.tap(find.byType(FilledButton));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() => loadAppLocalizations(const Locale('zh', 'CN')));
  setUp(
    () =>
        SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'}),
  );
  testWidgets('Flex购买页只保留一个可恢复付款的历史入口和一次历史读取', (t) async {
    t.view.physicalSize = const Size(1000, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final api = SalesAPI(TokenStorage(await SharedPreferences.getInstance()))
      ..closed = true;
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(TestAuth.new),
        backendApiProvider.overrideWith((ref) async => api),
        subscriptionProvider.overrideWith((ref) async => summary()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authNotifierProvider.future);
    await container.read(subscriptionProvider.future);
    await t.pumpWidget(surface(api, container: container));
    await t.pumpAndSettle();
    expect(find.text('Payment and recovery records'), findsOneWidget);
    expect(api.historyReads, 1);
    expect(api.attempts, isEmpty);
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'closed sales and unavailable history preserve direct owned invoice recovery',
    (t) async {
      t.view.physicalSize = const Size(1000, 1800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final api = SalesAPI(TokenStorage(await SharedPreferences.getInstance()))
        ..closed = true
        ..historyFails = true;
      final c = ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith(TestAuth.new),
          backendApiProvider.overrideWith((ref) async => api),
        ],
      );
      addTearDown(c.dispose);
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(
            home: VerstroPlanPickerPage(flexOrderID: '1'),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(api.detailReads, ['1']);
      expect(api.attempts, isEmpty);
      expect(find.text('TJRabPrwbZy45sbavfcjinPJC18kjpRTv8'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'verified quote rejection retires unsent intent and requires new consent',
    (t) async {
      t.view.physicalSize = const Size(1000, 1800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final prefs = await SharedPreferences.getInstance(),
          api = SalesAPI(TokenStorage(await SharedPreferences.getInstance()))
            ..rejectQuote = true
            ..fail = false;
      await t.pumpWidget(surface(api));
      await t.pumpAndSettle();
      await confirm(t);
      expect(api.attempts.length, 1);
      expect(
        prefs.getKeys().where((k) => k.startsWith('verstro_flex_purchase_v1_')),
        isEmpty,
      );
      expect(
        t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await confirm(t);
      expect(api.attempts.length, 2);
      expect(
        api.attempts[0]['idempotency_key'],
        isNot(api.attempts[1]['idempotency_key']),
      );
      expect(find.text('TJRabPrwbZy45sbavfcjinPJC18kjpRTv8'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'cold picker reads server qualification without provider prewarming',
    (t) async {
      final api = SalesAPI(TokenStorage(await SharedPreferences.getInstance()));
      final c = ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith(TestAuth.new),
          backendApiProvider.overrideWith((ref) async => api),
          plansProvider.overrideWith((ref) async => []),
        ],
      );
      addTearDown(c.dispose);
      await c.read(authNotifierProvider.future);
      await c.read(backendApiProvider.future);
      await c.read(plansProvider.future);
      expect(c.exists(subscriptionProvider), false);
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(home: VerstroPlanPickerPage()),
        ),
      );
      await t.pumpAndSettle();
      expect(api.subscriptionReads, 1);
      expect(find.byType(FlexSalesPanel), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'unknown purchase persists before write and remount recovers identical intent',
    (t) async {
      t.view.physicalSize = const Size(1000, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final prefs = await SharedPreferences.getInstance(),
          api = SalesAPI(TokenStorage(await SharedPreferences.getInstance()));
      await t.pumpWidget(surface(api));
      await t.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(
        t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await confirm(t);
      expect(api.attempts.length, 1);
      final stored = prefs
          .getKeys()
          .where((k) => k.startsWith('verstro_flex_purchase_v1_'))
          .single;
      expect(jsonDecode(prefs.getString(stored)!), api.attempts.single);
      expect(find.textContaining('Outcome unknown'), findsOneWidget);
      await t.pumpWidget(const MaterialApp(home: Scaffold()));
      api.fail = false;
      await t.pumpWidget(surface(api));
      await t.pumpAndSettle();
      expect(find.text('Recover this purchase attempt'), findsOneWidget);
      await t.ensureVisible(find.byType(FilledButton));
      await t.tap(find.byType(FilledButton));
      await t.pumpAndSettle();
      expect(api.attempts.length, 2);
      expect(api.attempts[0], api.attempts[1]);
      expect(prefs.getString(stored), isNull);
      expect(find.text('TJRabPrwbZy45sbavfcjinPJC18kjpRTv8'), findsOneWidget);
      expect(find.textContaining('1.00 USDT'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets('late invoice cannot reappear after account switch', (t) async {
    t.view.physicalSize = const Size(1000, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final api = SalesAPI(TokenStorage(await SharedPreferences.getInstance()))
      ..delayed = Completer<FlexPaymentDetail?>();
    final c = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(TestAuth.new),
        backendApiProvider.overrideWith((ref) async => api),
        subscriptionProvider.overrideWith((ref) async => summary()),
      ],
    );
    addTearDown(c.dispose);
    await t.pumpWidget(surface(api, container: c));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byType(CheckboxListTile));
    await t.tap(find.byType(CheckboxListTile));
    await t.pump();
    await t.ensureVisible(find.byType(FilledButton));
    await t.tap(find.byType(FilledButton));
    await t.pump();
    await t.pump();
    expect(api.attempts.length, 1);
    (c.read(authNotifierProvider.notifier) as TestAuth).switchUser(2);
    await t.pump();
    api.delayed!.complete(invoice());
    await t.pumpAndSettle();
    expect(find.text('TJRabPrwbZy45sbavfcjinPJC18kjpRTv8'), findsNothing);
    expect(find.textContaining('1.00 USDT'), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
