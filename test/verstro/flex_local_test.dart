import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:fl_clash/verstro/api/flex_local_models.dart';
import 'package:fl_clash/verstro/providers/flex_local_provider.dart';
import 'package:fl_clash/verstro/providers/auth_provider.dart';
import 'package:fl_clash/verstro/widgets/flex_local_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'support/test_auth.dart';

final now = DateTime.utc(2026, 10, 1, 8);
Map<String, dynamic> fixture() =>
    jsonDecode(
          File(
            'test/verstro/support/flex_local_snapshot.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>;
Map<String, dynamic> page() => fixture()['canonical'] as Map<String, dynamic>;
Map<String, dynamic> quote() => fixture()['quote'] as Map<String, dynamic>;
Map<String, dynamic> balance(Map<String, dynamic> p) =>
    p['canonical_records']['value'][0]['balance']['value']
        as Map<String, dynamic>;
Map<String, dynamic> history({bool more = false}) {
  final q = quote()..['product_id'] = 'flex-100gib';
  q['expires_at'] = 1; // 历史合同不能因报价过期丢失。
  Map<String, dynamic> row(String id) => {
    'order_id': id,
    'status': 'expired',
    'payable': false,
    'final_amount_cents': 997,
    'quote': q,
    'grant_id': null,
    'acceptance_state': null,
    'accepted_refund_states': [
      'cutoff_unknown',
      'payout_unknown',
      'completed',
      'consumed',
    ],
    'unaccepted_refund_state': 'payout_unknown',
    'incoming_return_states': ['completed', 'payout_unknown'],
    'payment_review_required': true,
  };
  return {
    'schema_version': 1,
    'as_of': now.toIso8601String(),
    'next_after_id': more ? '7' : null,
    'orders': more ? List.generate(20, (i) => row('${26 - i}')) : [row('7')],
  };
}

void main() {
  test('可信报价，过期/开销售/坏合同均关闭', () {
    expect(FlexLocalQuote.parse(quote(), now)?.price, '9.90 USDT');
    for (final mutate in <void Function(Map<String, dynamic>)>[
      (q) => q['purchase_enabled'] = true,
      (q) => q['local_only'] = false,
      (q) => q['expires_at'] = now.millisecondsSinceEpoch ~/ 1000,
      (q) => q['credit_applied_cents'] = 1,
      (q) => q['quote_hash'] = 'bad',
      (q) => q['access_policy']['registered_device_limit'] = 0,
    ]) {
      final q = quote();
      mutate(q);
      expect(FlexLocalQuote.parse(q, now), isNull);
    }
  });
  test('真实 canonical 状态不会吞掉余额页', () {
    for (final state in [
      'accepted',
      'activation_pending',
      'active',
      'completed',
      'review_required',
      'revoked',
    ]) {
      final p = page();
      p['canonical_records']['value'][0]['acceptance_state'] = state;
      expect(FlexLocalBalance.parsePage(p)?.length, 1, reason: state);
      final other = page()['canonical_records']['value'][0];
      other['ref'] = 'canonical:2';
      p['canonical_records']['value'].add(other);
      expect(FlexLocalBalance.parsePage(p)?.length, 2, reason: state);
    }
    final p = page();
    p['canonical_records']['value'][0]['acceptance_state'] = 'exhausted';
    expect(FlexLocalBalance.parsePage(p), isNull);
  });
  test('缺少显式 null 限制不是已确认合同', () {
    final q = quote();
    q['access_policy'].remove('registered_device_limit');
    expect(FlexLocalQuote.parse(q, now), isNull);
  });
  test('冻结扣可用，大整数不经 double，未知/分页不冒充 0', () {
    expect(
      FlexLocalBalance.parsePage(page())!.single.available,
      BigInt.from(80) * BigInt.from(1024).pow(3),
    );
    final p = page();
    balance(p).addAll({
      'base_quota_bytes': '9007199254740993',
      'effective_quota_bytes': '9007199254740993',
      'consumed_bytes': '0',
      'reserved_bytes': '0',
      'available_bytes': '9007199254740993',
    });
    expect(
      FlexLocalBalance.parsePage(p)!.single.available,
      BigInt.parse('9007199254740993'),
    );
    for (final mutate in <void Function(Map<String, dynamic>)>[
      (p) => p['status'] = 'partial',
      (p) => p['next_cursor'] = 'more',
      (p) => balance(p)['available_bytes'] = '-1',
      (p) => balance(p)['available_bytes'] = '107374182400',
      (p) => p['as_of'] = 'bad',
      (p) =>
          p['canonical_records']['value'][0]['commercial_validity']['expires_at'] =
              '2026-10-02',
    ]) {
      final p = page();
      mutate(p);
      expect(FlexLocalBalance.parsePage(p), isNull);
    }
  });
  testWidgets('默认隐藏且不读来源；预览无数据不展示假报价', (tester) async {
    int calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          flexLocalSourceProvider.overrideWithValue((uid) async {
            calls++;
            return null;
          }),
        ],
        child: const MaterialApp(
          locale: Locale('zh', 'CN'),
          supportedLocales: [Locale('zh', 'CN')],
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(body: SingleChildScrollView(child: FlexLocalCard())),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Flex 流量包'), findsNothing);
    expect(calls, 0);
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('enabled'),
        overrides: [
          flexLocalPreviewProvider.overrideWithValue(true),
          authNotifierProvider.overrideWith(TestAuth.new),
        ],
        child: const MaterialApp(
          locale: Locale('zh', 'CN'),
          supportedLocales: [Locale('zh', 'CN')],
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(body: SingleChildScrollView(child: FlexLocalCard())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('尚未接入可信数据'), findsOneWidget);
    expect(find.textContaining('9.90'), findsNothing);
  });
  testWidgets('实际卡片销售禁用，切换账户/退出不能残留旧余额', (tester) async {
    final next = Completer<FlexLocalData?>();
    final container = ProviderContainer(
      overrides: [
        flexLocalPreviewProvider.overrideWithValue(true),
        authNotifierProvider.overrideWith(TestAuth.new),
        flexLocalSourceProvider.overrideWithValue(
          (uid) async =>
              uid == 1 ? FlexLocalData(canonical: page()) : next.future,
        ),
      ],
    );
    addTearDown(container.dispose);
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
          home: Scaffold(body: SingleChildScrollView(child: FlexLocalCard())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('80 GiB'), findsOneWidget);
    expect(find.textContaining('冻结: 10 GiB'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    (container.read(authNotifierProvider.notifier) as TestAuth).loading();
    await tester.pump();
    expect(find.textContaining('80 GiB'), findsNothing);
    (container.read(authNotifierProvider.notifier) as TestAuth).switchUser(1);
    await tester.pumpAndSettle();
    expect(find.textContaining('80 GiB'), findsOneWidget);
    (container.read(authNotifierProvider.notifier) as TestAuth).switchUser(2);
    await tester.pump();
    expect(find.textContaining('80 GiB'), findsNothing);
    (container.read(authNotifierProvider.notifier) as TestAuth).logoutForTest();
    next.complete(FlexLocalData(canonical: page()));
    await tester.pumpAndSettle();
    expect(find.textContaining('80 GiB'), findsNothing);
  });
  test('历史合同过期仍可读，严格分页、状态与精确ID', () {
    expect(FlexLocalOrdersPage.parse(history())!.rows.single.incoming, [
      'completed',
      'payout_unknown',
    ]);
    expect(FlexLocalOrdersPage.parse(history(more: true))!.next, '7');
    final big = history();
    big['orders'][0]['order_id'] = '9007199254740993';
    expect(FlexLocalOrdersPage.parse(big)!.rows.single.id, '9007199254740993');
    for (final mutate in <void Function(Map<String, dynamic>)>[
      (h) => h['next_after_id'] = '7',
      (h) => h['orders'][0]['payable'] = true,
      (h) =>
          h['orders'][0]['incoming_return_states'] = ['completed', 'invented'],
      (h) => h['orders'][0].remove('payment_review_required'),
      (h) => h['orders'][0]['quote']['product_id'] = 'other',
      (h) => h['orders'][0]['order_id'] = '9223372036854775808',
      (h) => h['orders'].add(h['orders'][0]),
    ]) {
      final h = history();
      mutate(h);
      expect(FlexLocalOrdersPage.parse(h), isNull);
    }
  });
  for (final locale in [
    const Locale('zh', 'CN'),
    const Locale('en'),
    const Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hant',
      countryCode: 'TW',
    ),
  ]) {
    testWidgets('退款完成后的权益历史不承诺当前可用 $locale', (tester) async {
      final h = history();
      final row = (h['orders'] as List).single as Map<String, dynamic>;
      row['status'] = 'finished';
      row['grant_id'] = '4';
      row['acceptance_state'] = 'active';
      row['accepted_refund_states'] = ['completed'];
      row['unaccepted_refund_state'] = null;
      row['incoming_return_states'] = [];
      row['payment_review_required'] = false;
      final parsed = FlexLocalOrdersPage.parse(h);
      expect(parsed, isNotNull);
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
            body: FlexOrderHistorySection(history: parsed, onPage: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final english = locale.languageCode == 'en';
      final hant = locale.scriptCode == 'Hant';
      expect(
        find.textContaining(
          english
              ? 'Entitlement recorded'
              : hant
              ? '權益已入帳'
              : '权益已入账',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          english
              ? 'Active entitlement'
              : hant
              ? '活躍權益'
              : '活跃权益',
        ),
        findsNothing,
      );
      expect(
        find.text(
          english
              ? 'Entitlement refund returned to original source'
              : hant
              ? '權益退款已原路完成'
              : '权益退款已原路完成',
        ),
        findsOneWidget,
      );
    });

    testWidgets('恢复记录保留未知与已完成、复核邮箱及禁售 $locale', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            flexLocalPreviewProvider.overrideWithValue(true),
            authNotifierProvider.overrideWith(TestAuth.new),
            flexLocalSourceProvider.overrideWithValue(
              (_) async => FlexLocalData(canonical: page(), orders: history()),
            ),
          ],
          child: MaterialApp(
            locale: locale,
            supportedLocales: [locale],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const Scaffold(
              body: SingleChildScrollView(child: FlexLocalCard()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('feedback@verstro.com'), findsOneWidget);
      expect(find.textContaining('80 GiB'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      final english = locale.languageCode == 'en';
      final hant = locale.scriptCode == 'Hant';
      expect(
        find.textContaining(
          english
              ? 'refund result unknown'
              : hant
              ? '退款結果未知'
              : '退款结果未知',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          english
              ? 'return result unknown'
              : hant
              ? '返還結果未知'
              : '返还结果未知',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          english
              ? 'Unmatched incoming payment returned to original source'
              : hant
              ? '異常入款已原路退回'
              : '异常入款已原路退回',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          english
              ? 'cutoff result unknown'
              : hant
              ? '消費截止結果未知'
              : '消费截止结果未知',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          english
              ? 'Entitlement refund returned to original source'
              : hant
              ? '權益退款已原路完成'
              : '权益退款已原路完成',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          english
              ? 'no payout'
              : hant
              ? '無退款出款'
              : '无退款出款',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('分页加载撤旧记录，切换账户重置游标，退出丢弃迟到结果', (tester) async {
    final oldPage = Completer<FlexLocalData?>();
    final seen = <String?>[];
    late ProviderContainer container;
    container = ProviderContainer(
      overrides: [
        flexLocalPreviewProvider.overrideWithValue(true),
        authNotifierProvider.overrideWith(TestAuth.new),
        flexLocalSourceProvider.overrideWithValue((uid) async {
          final cursor = container.read(flexLocalCursorProvider);
          seen.add(cursor);
          if (uid != 1) return const FlexLocalData();
          if (cursor != null) return oldPage.future;
          return FlexLocalData(canonical: page(), orders: history(more: true));
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: FlexLocalCard())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final older = find.byKey(const ValueKey('flex-orders-older'));
    await tester.ensureVisible(older);
    await tester.tap(older);
    await tester.pump();
    expect(container.read(flexLocalCursorProvider), '7');
    expect(find.textContaining('feedback@verstro.com'), findsNothing);
    final auth = container.read(authNotifierProvider.notifier) as TestAuth;
    auth.switchUser(2);
    await tester.pumpAndSettle();
    expect(container.read(flexLocalCursorProvider), isNull);
    expect(seen, contains('7'));
    auth.logoutForTest();
    oldPage.complete(FlexLocalData(canonical: page(), orders: history()));
    await tester.pumpAndSettle();
    expect(find.textContaining('feedback@verstro.com'), findsNothing);
    expect(find.textContaining('80 GiB'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
