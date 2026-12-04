import 'package:dio/dio.dart';
import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/verstro/api/account_entitlement_models.dart';
import 'package:fl_clash/verstro/api/api_exceptions.dart';
import 'package:fl_clash/verstro/api/api_models.dart';
import 'package:fl_clash/verstro/api/backend_api.dart';
import 'package:fl_clash/verstro/api/token_storage.dart';
import 'package:fl_clash/verstro/pages/plan_picker_page.dart';
import 'package:fl_clash/verstro/providers/account_entitlements_provider.dart';
import 'package:fl_clash/verstro/providers/agent_provider.dart';
import 'package:fl_clash/verstro/providers/auth_provider.dart';
import 'package:fl_clash/verstro/providers/backend_api_provider.dart';
import 'package:fl_clash/verstro/providers/credit_provider.dart';
import 'package:fl_clash/verstro/providers/orders_provider.dart';
import 'package:fl_clash/verstro/providers/promotions_provider.dart';
import 'package:fl_clash/verstro/providers/trial_provider.dart';
import 'package:fl_clash/verstro/util/purchase_route.dart';
import 'package:fl_clash/verstro/widgets/account_entitlements_card.dart';
import 'package:fl_clash/verstro/widgets/trial_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _service({
  required String status,
  String planId = '',
  List<Map<String, dynamic>> current = const [],
  List<Map<String, dynamic>> pending = const [],
}) => {
  'as_of': '2026-09-22T06:00:00Z',
  'revision': 'rev',
  'history_revision': 'hist',
  'current_service': {
    'status': status,
    'plan_id': planId,
    'squad_tier': planId == 'trial' ? 'standard' : '',
    'remaining_bytes': 0,
    'max_devices': planId == 'trial' ? 1 : 0,
    'manual_node_selection': false,
  },
  'current': current,
  'pending': pending,
  'history': <Map<String, dynamic>>[],
  'conversion_capability': {
    'quote_supported': false,
    'execute_supported': false,
    'reason': 'cutoff_unsupported',
  },
};

Map<String, dynamic> _grant({
  required int id,
  required String kind,
  required String planId,
  required String status,
}) => {
  'grant_id': id,
  'source_kind': kind,
  'source_order_id': kind == 'order' ? 100 + id : null,
  'plan_id': planId,
  'plan_name': planId,
  'squad_tier': 'standard',
  'status': status,
  'starts_at': '2026-09-22T06:00:00Z',
  'active_until': '2026-09-25T06:00:00Z',
  'remaining_service_seconds': 259200,
  'quota_bytes': 1024,
  'consumed_bytes': 0,
  'remaining_bytes': 1024,
  'is_estimated': status != 'active',
};

AccountEntitlements _parsed(Map<String, dynamic> raw) =>
    AccountEntitlements.fromJson(raw);

class _VerifiedAuth extends AuthNotifier {
  @override
  Future<AuthState> build() async => AuthState(
    user: UserDto(
      id: 1,
      email: 'trial-user@example.test',
      emailVerifiedAt: DateTime.utc(2026, 9, 22),
      createdAt: DateTime.utc(2026, 9, 22),
    ),
  );
}

class _TrialApi extends BackendApi {
  _TrialApi(TokenStorage token)
    : super(baseUrl: 'https://example.test', token: token, dio: Dio());

  @override
  Future<SubscriptionDto> getSubscription() async => const SubscriptionDto(
    hasSubscription: false,
    subscriptionUrl: null,
    currentPlanId: null,
    periodStartedAt: null,
    periodExpiresAt: null,
    trafficLimitBytes: 0,
    trafficUsedBytes: 0,
    isExpired: false,
  );

  Object? claimError;
  int claims = 0;

  @override
  Future<void> claimTrial() async {
    claims++;
    final error = claimError;
    if (error != null) throw error;
  }
}

class _CountingEntitlements extends AccountEntitlementsNotifier {
  _CountingEntitlements(this.onRead);

  final void Function() onRead;

  @override
  Future<AccountEntitlements?> build() async {
    onRead();
    return null;
  }
}

class _FixedEntitlements extends AccountEntitlementsNotifier {
  _FixedEntitlements(this.raw);

  final Map<String, dynamic> raw;

  @override
  Future<AccountEntitlements?> build() async =>
      AccountEntitlements.fromJson(raw);
}

SubscriptionDto _subscription({required bool active}) => SubscriptionDto(
  hasSubscription: active,
  subscriptionUrl: null,
  currentPlanId: active ? 'trial' : null,
  periodStartedAt: null,
  periodExpiresAt: null,
  trafficLimitBytes: 0,
  trafficUsedBytes: 0,
  isExpired: false,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => loadAppLocalizations(const Locale('en')));

  test('待生效试用或空的 pending_sync 显示开通中，付费同步不冒充试用', () {
    final trialPending = _parsed(
      _service(
        status: 'pending_sync',
        pending: [
          _grant(
            id: 7,
            kind: 'trial',
            planId: 'trial',
            status: 'activation_pending',
          ),
        ],
      ),
    );
    final bareSync = _parsed(_service(status: 'pending_sync'));
    final paidSync = _parsed(
      _service(
        status: 'pending_sync',
        planId: 'monthly',
        current: [
          _grant(id: 8, kind: 'order', planId: 'monthly', status: 'active'),
        ],
      ),
    );
    final none = _parsed(_service(status: 'none'));

    expect(trialProvisioningInProgress(trialPending), isTrue);
    expect(planPickerServiceBanner(trialPending), 'trial_activating');
    expect(trialProvisioningInProgress(bareSync), isTrue);
    expect(planPickerServiceBanner(bareSync), 'trial_activating');
    expect(trialProvisioningInProgress(paidSync), isFalse);
    expect(planPickerServiceBanner(paidSync), isNull);
    expect(planPickerServiceBanner(none), 'none');
  });

  test('只有已领取或开通结果未知才在失败后刷新账户', () {
    expect(
      shouldRefreshAccountAfterTrialClaimFailure(
        const ConflictException('trial_claimed', 'claimed'),
      ),
      isTrue,
    );
    expect(
      shouldRefreshAccountAfterTrialClaimFailure(
        const ServerException('pending', 500),
      ),
      isTrue,
    );
    expect(
      shouldRefreshAccountAfterTrialClaimFailure(
        const BadRequestException('email_unverified', 'verify'),
      ),
      isFalse,
    );
    expect(
      shouldRefreshAccountAfterTrialClaimFailure(
        const ForbiddenException('trial_disabled', 'off'),
      ),
      isFalse,
    );
    expect(
      shouldRefreshAccountAfterTrialClaimFailure(
        const NetworkException('offline'),
      ),
      isFalse,
    );
    expect(
      shouldRefreshAccountAfterTrialClaimFailure(
        const ConflictException('has_subscription', 'exists'),
      ),
      isFalse,
    );
  });

  testWidgets('套餐页在试用开通中收起付费空态，订阅仍无效时不靠文案进首页', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final raw = _service(
      status: 'pending_sync',
      pending: [
        _grant(
          id: 7,
          kind: 'trial',
          planId: 'trial',
          status: 'activation_pending',
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_VerifiedAuth.new),
        subscriptionProvider.overrideWith(
          (ref) async => _subscription(active: false),
        ),
        plansProvider.overrideWith(
          (ref) async => const [
            PlanDto(
              id: 'monthly',
              name: 'Standard monthly',
              durationDays: 30,
              priceUsd: '6.00',
              squadTier: 'standard',
              trafficLimitBytes: 1024,
            ),
          ],
        ),
        activePromotionsProvider.overrideWith(
          (ref) async =>
              const PromotionCatalogState(supported: true, promotions: []),
        ),
        myPromotionsProvider.overrideWith(
          (ref) async => const MyPromotionsState(supported: false),
        ),
        creditProvider.overrideWith(
          (ref) async => const CreditDto(balanceCents: 0, credits: []),
        ),
        agentProvider.overrideWith(
          (ref) async => AgentDto.fromJson(<String, dynamic>{}),
        ),
        trialStatusProvider.overrideWith(
          (ref) async => const TrialStatusDto(
            enabled: true,
            claimed: true,
            days: 3,
            trafficGb: 10,
          ),
        ),
        accountEntitlementsProvider.overrideWith(() => _FixedEntitlements(raw)),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: VerstroPlanPickerPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('trial-activating-status')),
      findsOneWidget,
    );
    expect(find.text(appLocalizations.vTrialActivating), findsWidgets);
    expect(find.text(appLocalizations.vPlanRenewalNone), findsNothing);
    expect(find.text(appLocalizations.vEntNone), findsNothing);
    expect(find.byKey(const ValueKey('renew-standard')), findsNothing);
    expect(find.byKey(const Key('plan_pick_monthly')), findsOneWidget);
  });

  testWidgets('套餐页内嵌权益卡是信息模式且应用内进入无退出按钮', (tester) async {
    SharedPreferences.setMockInitialValues({});
    // 已生效试用：内嵌卡必须只提供上下文，不能再次跳回套餐页（死循环）。
    final raw = _service(
      status: 'active',
      planId: 'trial',
      current: [
        _grant(id: 9, kind: 'trial', planId: 'trial', status: 'active'),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_VerifiedAuth.new),
        subscriptionProvider.overrideWith(
          (ref) async => _subscription(active: false),
        ),
        plansProvider.overrideWith(
          (ref) async => const [
            PlanDto(
              id: 'monthly',
              name: 'Standard monthly',
              durationDays: 30,
              priceUsd: '6.00',
              squadTier: 'standard',
              trafficLimitBytes: 1024,
            ),
          ],
        ),
        activePromotionsProvider.overrideWith(
          (ref) async =>
              const PromotionCatalogState(supported: true, promotions: []),
        ),
        myPromotionsProvider.overrideWith(
          (ref) async => const MyPromotionsState(supported: false),
        ),
        creditProvider.overrideWith(
          (ref) async => const CreditDto(balanceCents: 0, credits: []),
        ),
        agentProvider.overrideWith(
          (ref) async => AgentDto.fromJson(<String, dynamic>{}),
        ),
        trialStatusProvider.overrideWith(
          (ref) async => const TrialStatusDto(
            enabled: true,
            claimed: true,
            days: 3,
            trafficGb: 10,
          ),
        ),
        accountEntitlementsProvider.overrideWith(() => _FixedEntitlements(raw)),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: VerstroPlanPickerPage(showLogout: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('buy-paid-plan')), findsNothing);
    expect(find.byKey(const ValueKey('renew-standard')), findsNothing);
    expect(find.byKey(const ValueKey('renew-premium')), findsNothing);
    expect(find.byKey(const ValueKey('conversion-preview')), findsNothing);
    // 试用无剩余付费权益：独立购买开关同样隐藏。
    expect(find.byKey(const ValueKey('purchase-independent')), findsNothing);
    // 应用内进入：有返回路径，不提供退出登录。
    expect(find.byIcon(Icons.logout), findsNothing);
    expect(find.byTooltip(appLocalizations.vAcctRefresh), findsOneWidget);
    expect(find.byKey(const Key('plan_pick_monthly')), findsOneWidget);
  });

  testWidgets('门禁场景套餐页保留退出登录逃生口', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final raw = _service(status: 'none');
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_VerifiedAuth.new),
        subscriptionProvider.overrideWith(
          (ref) async => _subscription(active: false),
        ),
        plansProvider.overrideWith(
          (ref) async => const [
            PlanDto(
              id: 'monthly',
              name: 'Standard monthly',
              durationDays: 30,
              priceUsd: '6.00',
              squadTier: 'standard',
              trafficLimitBytes: 1024,
            ),
          ],
        ),
        activePromotionsProvider.overrideWith(
          (ref) async =>
              const PromotionCatalogState(supported: true, promotions: []),
        ),
        myPromotionsProvider.overrideWith(
          (ref) async => const MyPromotionsState(supported: false),
        ),
        creditProvider.overrideWith(
          (ref) async => const CreditDto(balanceCents: 0, credits: []),
        ),
        agentProvider.overrideWith(
          (ref) async => AgentDto.fromJson(<String, dynamic>{}),
        ),
        trialStatusProvider.overrideWith(
          (ref) async => const TrialStatusDto(
            enabled: true,
            claimed: false,
            days: 3,
            trafficGb: 10,
          ),
        ),
        accountEntitlementsProvider.overrideWith(() => _FixedEntitlements(raw)),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: VerstroPlanPickerPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.logout), findsOneWidget);
  });

  testWidgets('领取成功会刷新权益；订阅随后有效则停止轮询', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final api = _TrialApi(TokenStorage(await SharedPreferences.getInstance()));
    var entitlements = 0;
    var subscriptions = 0;
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_VerifiedAuth.new),
        backendApiProvider.overrideWith((ref) async => api),
        trialStatusProvider.overrideWith(
          (ref) async => const TrialStatusDto(
            enabled: true,
            claimed: false,
            days: 3,
            trafficGb: 10,
          ),
        ),
        accountEntitlementsProvider.overrideWith(
          () => _CountingEntitlements(() => entitlements++),
        ),
        subscriptionProvider.overrideWith((ref) async {
          subscriptions++;
          return _subscription(active: subscriptions >= 2);
        }),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    container.listen(accountEntitlementsProvider, (_, _) {});
    container.listen(subscriptionProvider, (_, _) {});
    await container.read(accountEntitlementsProvider.future);
    await container.read(subscriptionProvider.future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: TrialCard(pollInterval: Duration.zero, pollAttempts: 3),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final before = entitlements;
    await tester.tap(find.text(appLocalizations.vTrialClaimNow));
    await tester.pumpAndSettle();

    expect(api.claims, 1);
    expect(entitlements, greaterThan(before));
    expect(find.text(appLocalizations.vTrialActivated), findsOneWidget);
    expect(subscriptions, 2);
  });

  testWidgets('开通结果未知会刷新并短轮询，未验证邮箱不会', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final api = _TrialApi(TokenStorage(await SharedPreferences.getInstance()));
    api.claimError = const ServerException('outcome unknown', 500);
    var entitlements = 0;
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_VerifiedAuth.new),
        backendApiProvider.overrideWith((ref) async => api),
        trialStatusProvider.overrideWith(
          (ref) async => const TrialStatusDto(
            enabled: true,
            claimed: false,
            days: 3,
            trafficGb: 10,
          ),
        ),
        accountEntitlementsProvider.overrideWith(
          () => _CountingEntitlements(() => entitlements++),
        ),
        subscriptionProvider.overrideWith(
          (ref) async => _subscription(active: false),
        ),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    container.listen(accountEntitlementsProvider, (_, _) {});
    await container.read(accountEntitlementsProvider.future);

    Future<void> pumpCard() async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: TrialCard(pollInterval: Duration.zero, pollAttempts: 1),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpCard();
    final beforeUnknown = entitlements;
    await tester.tap(find.text(appLocalizations.vTrialClaimNow));
    await tester.pumpAndSettle();
    expect(entitlements, greaterThan(beforeUnknown));

    api.claimError = const BadRequestException('email_unverified', 'verify');
    final beforeVerify = entitlements;
    await tester.tap(find.text(appLocalizations.vTrialClaimNow));
    await tester.pumpAndSettle();
    expect(entitlements, beforeVerify);
  });

  testWidgets('权益卡在试用开通中不把续购当作主按钮', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(_VerifiedAuth.new),
        accountEntitlementsProvider.overrideWith(
          () => _FixedEntitlements(
            _service(
              status: 'pending_sync',
              pending: [
                _grant(
                  id: 7,
                  kind: 'trial',
                  planId: 'trial',
                  status: 'activation_pending',
                ),
              ],
            ),
          ),
        ),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: AccountEntitlementsCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(appLocalizations.vTrialActivating), findsOneWidget);
    expect(find.text(appLocalizations.vEntNone), findsNothing);
    expect(find.byKey(const ValueKey('renew-standard')), findsNothing);
  });
}
