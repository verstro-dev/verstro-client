import 'package:prism_ui/loading.dart' show ActivityIndicator;
import 'package:prism_ui/shape.dart' show AppShape;
import 'package:fl_clash/ui/icons/icons.dart' show AppGlyphs, GlyphIcon;
import 'package:fl_clash/verstro/widgets/account_entitlements_card.dart'
    show entitlementBytes;
import 'package:fl_clash/common/common.dart' show appLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exceptions.dart';
import '../api/api_models.dart';
import '../providers/auth_provider.dart';
import '../providers/backend_api_provider.dart';
import '../providers/credit_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/promotions_provider.dart';
import '../util/plan_display.dart';
import '../util/purchase_route.dart';
import '../widgets/trial_card.dart';
import '../widgets/flex_local_card.dart';
import '../widgets/flex_sales_panel.dart';
import 'usdt_invoice_page.dart';
import 'account_page.dart' show MembershipCardEntry, OrderHistoryEntry;
import 'entitlement_conversion_page.dart';
import 'my_promotions_page.dart';
import '../providers/account_refresh.dart';
import '../providers/account_entitlements_provider.dart';

({String? couponError, String? pageError}) classifyPromotionQuoteError(
  BackendException error, {
  required String couponCode,
}) {
  if (couponCode.isNotEmpty && error.code == 'invalid_coupon') {
    return (couponError: error.message, pageError: null);
  }
  return (couponError: null, pageError: error.message);
}

class VerstroPlanPickerPage extends ConsumerStatefulWidget {
  const VerstroPlanPickerPage({
    super.key,
    this.onOrderCreated,
    this.independent = false,
    this.showLogout = true,
    this.flexOrderID,
    this.renewalTier,
  });

  final void Function(OrderDto order)? onOrderCreated;
  final bool independent;
  final bool showLogout;
  final String? flexOrderID;
  final String? renewalTier;

  @override
  ConsumerState<VerstroPlanPickerPage> createState() =>
      _VerstroPlanPickerPageState();
}

typedef _PurchaseReview = ({
  int ownerId,
  bool independent,
  PurchaseRouteKind? route,
  PromotionQuoteRequest request,
  PromotionQuoteDto? quote,
});

class _VerstroPlanPickerPageState extends ConsumerState<VerstroPlanPickerPage> {
  late bool _independent = widget.independent;
  final _coupon = TextEditingController();
  final _reviewKey = GlobalKey();
  int _generation = 0;
  PlanDto? _selectedPlan;
  _PurchaseReview? _review;
  bool _preparing = false;
  bool _submitting = false;
  bool _showCoupon = false;
  String? _error;
  String? _couponError;

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  void _resetReview({bool clearSelection = true}) {
    _generation++;
    _review = null;
    _preparing = false;
    _error = null;
    _couponError = null;
    if (clearSelection) _selectedPlan = null;
  }

  void _refresh() {
    setState(_resetReview);
    invalidateAccount(ref.invalidate);
    ref.invalidate(plansProvider);
    ref.invalidate(creditProvider);
  }

  bool _isCurrent(int generation, int ownerId) {
    if (!mounted || generation != _generation) return false;
    final auth = ref.read(authNotifierProvider);
    return !auth.isLoading && !auth.hasError && auth.value?.user?.id == ownerId;
  }

  PromotionQuoteRequest _requestFor(PlanDto plan) => PromotionQuoteRequest(
    planId: plan.id,
    planVersionId: plan.planVersionId,
    basePriceCents: plan.expectedBasePriceCents,
    couponCode: _coupon.text.trim(),
  );

  void _scrollToReview() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _reviewKey.currentContext;
      if (context == null || !context.mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 220),
        alignment: 0.05,
      );
    });
  }

  Future<void> _prepareReview(
    PlanDto plan, {
    bool scroll = false,
    String? notice,
  }) async {
    if (_submitting || !plan.purchaseAvailable) return;
    final auth = ref.read(authNotifierProvider);
    final ownerId = auth.value?.user?.id;
    if (auth.isLoading || auth.hasError || ownerId == null) return;
    final generation = ++_generation;
    final request = _requestFor(plan);
    final independent = _independent;
    setState(() {
      _selectedPlan = plan;
      _review = null;
      _preparing = true;
      _error = null;
      _couponError = null;
    });
    if (scroll) _scrollToReview();
    try {
      if (plan.planVersionId <= 0) {
        ref.invalidate(plansProvider);
        setState(() => _error = appLocalizations.vPlanPriceChanged);
        return;
      }
      PurchaseRouteKind? route;
      if (!independent) {
        final api = await ref.read(backendApiProvider.future);
        if (!_isCurrent(generation, ownerId)) return;
        final snapshot = await api.getAccountEntitlements();
        if (!_isCurrent(generation, ownerId)) return;
        route = classifyPurchaseRoute(
          targetTier: plan.squadTier,
          snapshot: snapshot,
        ).kind;
        if (route == PurchaseRouteKind.unverified) {
          setState(
            () => _error = appLocalizations.vPurchaseEntitlementsUnverified,
          );
          return;
        }
      }
      PromotionQuoteDto? quote;
      if (route != PurchaseRouteKind.upgrade) {
        final provider = promotionQuoteProvider(request);
        ref.invalidate(provider);
        final state = await ref.read(provider.future);
        if (!_isCurrent(generation, ownerId)) return;
        quote = state.quote;
        if (state.supported && (quote == null || quote.isExpired)) {
          setState(() => _error = appLocalizations.vPurchaseQuoteRefresh);
          return;
        }
        if (!state.supported && request.couponCode.isNotEmpty) {
          setState(() => _couponError = appLocalizations.vPromotionUnsupported);
          return;
        }
      }
      if (!_isCurrent(generation, ownerId)) return;
      setState(() {
        _review = (
          ownerId: ownerId,
          independent: independent,
          route: route,
          request: request,
          quote: quote,
        );
        _error = notice;
      });
    } on BackendException catch (error) {
      if (!_isCurrent(generation, ownerId)) return;
      final presentation = classifyPromotionQuoteError(
        error,
        couponCode: request.couponCode,
      );
      setState(() {
        _couponError = presentation.couponError;
        _error = presentation.pageError;
      });
    } catch (_) {
      if (!_isCurrent(generation, ownerId)) return;
      setState(() => _error = appLocalizations.vPurchaseQuoteRefresh);
    } finally {
      if (_isCurrent(generation, ownerId)) {
        setState(() => _preparing = false);
        if (scroll) _scrollToReview();
      }
    }
  }

  void _changeMode(bool independent) {
    setState(() {
      _independent = independent;
      _resetReview();
    });
  }

  Future<void> _confirmOrder(PlanDto plan, _PurchaseReview review) async {
    if (_submitting || _preparing || _review != review) return;
    final ownerId = review.ownerId;
    final generation = _generation;
    if (!_isCurrent(generation, ownerId) ||
        review.independent != _independent ||
        review.request != _requestFor(plan)) {
      return;
    }
    if (review.quote?.isExpired == true) {
      await _prepareReview(plan, notice: appLocalizations.vPlanPriceChanged);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    var refreshQuote = false;
    var refreshIndependent = false;
    try {
      if (review.route == PurchaseRouteKind.upgrade) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EntitlementConversionPage(
              initialTargetTier: plan.squadTier,
              initialCouponCode: review.request.couponCode,
              initialUseCredit: true,
              intentOwnerId: ownerId,
            ),
          ),
        );
        return;
      }
      final api = await ref.read(backendApiProvider.future);
      if (!_isCurrent(generation, ownerId)) return;
      if (!review.independent) {
        final snapshot = await api.getAccountEntitlements();
        if (!_isCurrent(generation, ownerId)) return;
        final latest = classifyPurchaseRoute(
          targetTier: plan.squadTier,
          snapshot: snapshot,
        ).kind;
        if (latest != review.route) {
          setState(() {
            _review = null;
            _error = latest == PurchaseRouteKind.upgrade
                ? appLocalizations.vPurchaseUpgradeRequired
                : latest == PurchaseRouteKind.unverified
                ? appLocalizations.vPurchaseEntitlementsUnverified
                : appLocalizations.vPurchaseReviewChanged;
          });
          return;
        }
      }
      if (review.quote?.isExpired == true) {
        refreshQuote = true;
        return;
      }
      final order = await api
          .createOrder(
            plan.id,
            purchaseMode: review.independent ? 'independent' : 'automatic',
            couponCode: review.request.couponCode,
            promotionQuoteToken: review.quote?.quoteToken,
            expectedPlanVersionId: review.request.planVersionId,
            expectedBasePriceCents: review.request.basePriceCents,
          )
          .timeout(const Duration(seconds: 15));
      if (!_isCurrent(generation, ownerId)) return;
      invalidateAccount(ref.invalidate);
      ref.invalidate(creditProvider);
      ref.invalidate(orderDetailStreamProvider);
      ref.invalidate(ordersListProvider);
      setState(() {
        _submitting = false;
        _resetReview();
      });
      if (widget.onOrderCreated case final onOrderCreated?) {
        onOrderCreated(order);
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VerstroUsdtInvoicePage(order: order),
          ),
        );
      }
    } on BackendException catch (error) {
      if (!_isCurrent(generation, ownerId)) return;
      switch (classifyPurchaseOrderError(error.code)) {
        case PurchaseOrderErrorKind.historyReviewRequired:
          if (!review.independent) {
            refreshIndependent = await _confirmIndependentReview();
          }
          if (!_isCurrent(generation, ownerId)) return;
          setState(() {
            _review = null;
            _error = appLocalizations.vPurchaseHistoryReview;
          });
        case PurchaseOrderErrorKind.upgradeRequired:
        case PurchaseOrderErrorKind.entitlementsUnverified:
          setState(() {
            _review = null;
            _error = error.code == 'entitlement_upgrade_required'
                ? appLocalizations.vPurchaseUpgradeRequired
                : appLocalizations.vPurchaseEntitlementsUnverified;
          });
        case PurchaseOrderErrorKind.invalidCoupon:
          setState(() {
            _review = null;
            _showCoupon = true;
            _couponError = error.message;
          });
        case PurchaseOrderErrorKind.priceChanged:
          ref.invalidate(plansProvider);
          setState(() {
            _review = null;
            _error = appLocalizations.vPlanPriceChanged;
          });
        case PurchaseOrderErrorKind.other:
          if (error.code == 'promotion_quote_expired' ||
              error.code == 'promotion_quote_changed') {
            refreshQuote = true;
          } else {
            setState(() => _error = error.message);
          }
      }
    } catch (error) {
      if (!_isCurrent(generation, ownerId)) return;
      setState(
        () => _error = appLocalizations.vPlanCreateOrderFailed('$error'),
      );
    } finally {
      if (_isCurrent(generation, ownerId)) {
        setState(() {
          _submitting = false;
          if (refreshIndependent) _independent = true;
        });
        if (refreshQuote || refreshIndependent) {
          await _prepareReview(
            plan,
            notice: refreshQuote ? appLocalizations.vPlanPriceChanged : null,
          );
        }
      }
    }
  }

  Future<bool> _confirmIndependentReview() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(appLocalizations.vPurchaseHistoryReviewTitle),
            content: Text(appLocalizations.vPurchaseHistoryReviewBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(appLocalizations.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(appLocalizations.vPurchaseReviewTitle),
              ),
            ],
          ),
        ) ??
        false;
  }

  String get _title {
    if (_independent) return appLocalizations.vPurchaseIndependentTitle;
    return switch (widget.renewalTier) {
      'premium' => appLocalizations.vEntRenewPremium,
      'standard' => appLocalizations.vEntRenewStandard,
      _ => appLocalizations.vPlanPickTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authNotifierProvider, (previous, next) {
      if (identical(previous, next)) return;
      _resetReview();
      _submitting = false;
      _coupon.clear();
      _showCoupon = false;
      if (previous?.value?.user?.id != null &&
          previous?.value?.user?.id != next.value?.user?.id) {
        _independent = false;
      }
    });
    final sub = ref.watch(subscriptionProvider);
    final auth = ref.watch(authNotifierProvider);
    final authorized = auth.asData?.value.isLoggedIn == true;
    final flex =
        authorized &&
        (sub.asData?.value.flexSalesAvailable == true ||
            sub.asData?.value.flexConnection != null);

    Widget body;
    if (auth.hasError || sub.hasError) {
      body = _ErrorRetry(
        message: appLocalizations.vPurchaseLoadRetry,
        onRetry: () {
          if (auth.hasError) ref.invalidate(authNotifierProvider);
          ref.invalidate(subscriptionProvider);
        },
      );
    } else if (auth.isLoading || sub.isLoading) {
      body = const Center(child: ActivityIndicator());
    } else if (!authorized) {
      body = _ErrorRetry(
        message: appLocalizations.vPurchaseSignInAgain,
        onRetry: () {
          if (!widget.showLogout && Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            ref.invalidate(authNotifierProvider);
          }
        },
      );
    } else if (flex) {
      body = FlexSalesPanel(
        key: ValueKey('flex-sales-${auth.value?.user?.id}'),
        initialOrderID: widget.flexOrderID,
        enabled: true,
      );
    } else {
      body = ref
          .watch(plansProvider)
          .when(
            loading: () => const Center(child: ActivityIndicator()),
            error: (error, _) => _ErrorRetry(
              message: appLocalizations.vPlanLoadFailed('$error'),
              onRetry: _refresh,
            ),
            data: (plans) => _buildPlans(context, plans),
          );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(flex ? 'Flex' : _title),
        actions: [
          if (authorized && !flex)
            IconButton(
              icon: const GlyphIcon(AppGlyphs.refresh),
              tooltip: appLocalizations.vAcctRefresh,
              onPressed: _submitting ? null : _refresh,
            ),
          if (widget.showLogout)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: appLocalizations.vPlanLogout,
              onPressed: _submitting
                  ? null
                  : () => ref.read(authNotifierProvider.notifier).logout(),
            ),
        ],
      ),
      body: SafeArea(top: false, child: body),
    );
  }

  Widget _buildPlans(BuildContext context, List<PlanDto> plans) {
    final entitlements = ref.watch(accountEntitlementsProvider).value;
    final current = entitlements?.currentService;
    final serviceBanner = planPickerServiceBanner(entitlements);
    final showIndependent =
        widget.independent || independentPurchaseVisible(entitlements);
    final standard = plans
        .where((plan) => plan.squadTier == 'standard')
        .toList();
    final premium = plans.where((plan) => plan.squadTier == 'premium').toList();
    final unknown = plans
        .where(
          (plan) => !const {'standard', 'premium'}.contains(plan.squadTier),
        )
        .toList();
    final premiumFirst =
        widget.renewalTier == 'premium' ||
        (current?.status == 'active' && current?.squadTier == 'premium');
    final otherPlans = premiumFirst && premium.isNotEmpty && standard.isNotEmpty
        ? ExpansionTile(
            key: const ValueKey('other-plans'),
            tilePadding: EdgeInsets.zero,
            title: Text(appLocalizations.vPlanOtherPlans),
            subtitle: Text(appLocalizations.vPlanStandardAfterPremium),
            children: [_tierSection(standard, premium: false)],
          )
        : null;
    final sections = <Widget>[
      if (premiumFirst && premium.isNotEmpty) ...[
        _tierSection(premium, premium: true),
      ] else ...[
        if (standard.isNotEmpty) _tierSection(standard, premium: false),
        if (premium.isNotEmpty) _tierSection(premium, premium: true),
      ],
      if (unknown.isNotEmpty) ...[
        _tierHeader(
          context,
          appLocalizations.vPlanTierUnknown,
          appLocalizations.vPlanTierUnknownDesc,
        ),
        ..._planChoices(unknown),
      ],
    ];
    PlanDto? selected;
    for (final plan in plans) {
      if (plan.id == _selectedPlan?.id) {
        selected = plan;
        break;
      }
    }
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showLogout) const FlexLocalCard(),
              if (current?.status == 'active' && current!.planId.isNotEmpty)
                Text(
                  [
                    localizedPlanName(current.planId, current.planId),
                    if (current.activeUntil case final until?)
                      appLocalizations.vAcctExpiresOn(
                        MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(until.toLocal()),
                      ),
                  ].join(' · '),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (serviceBanner != null)
                Padding(
                  key: ValueKey(
                    serviceBanner == 'trial_activating'
                        ? 'trial-activating-status'
                        : 'renewal-status',
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(switch (serviceBanner) {
                    'trial_activating' => appLocalizations.vTrialActivating,
                    'expired' => appLocalizations.vPlanRenewalExpired,
                    'exhausted' => appLocalizations.vPlanRenewalExhausted,
                    _ => appLocalizations.vPlanRenewalNone,
                  }),
                ),
              if (showIndependent)
                SwitchListTile(
                  key: const ValueKey('purchase-independent'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(appLocalizations.vPurchaseIndependentTitle),
                  subtitle: Text(
                    _independent
                        ? appLocalizations.vPurchaseIndependentHint
                        : appLocalizations.vPurchaseAutomaticHint,
                  ),
                  value: _independent,
                  onChanged: _submitting ? null : _changeMode,
                ),
              if (widget.showLogout && current?.status != 'active')
                const TrialCard(),
              const SizedBox(height: 12),
              if (plans.isEmpty)
                _ErrorRetry(
                  message: appLocalizations.vPurchaseNoPlans,
                  onRetry: _refresh,
                )
              else
                ...sections,
              if (selected != null) _buildReview(context, selected),
              if (otherPlans != null) otherPlans,
              if (widget.showLogout) ...[
                const OrderHistoryEntry(),
                const MembershipCardEntry(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _tierSection(List<PlanDto> plans, {required bool premium}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _tierHeader(
            context,
            premium
                ? appLocalizations.vPlanTierPremium
                : appLocalizations.vPlanTierStandard,
            premium
                ? appLocalizations.vPlanTierPremiumDesc
                : appLocalizations.vPlanTierStandardDesc,
          ),
          ..._planChoices(plans),
        ],
      ),
    );
  }

  Iterable<Widget> _planChoices(List<PlanDto> plans) {
    return plans.map(
      (plan) => _PlanChoice(
        plan: plan,
        selected: _selectedPlan?.id == plan.id,
        onSelect: _submitting || !plan.purchaseAvailable
            ? null
            : () => _prepareReview(plan, scroll: true),
      ),
    );
  }

  Widget _tierHeader(BuildContext context, String title, String description) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReview(BuildContext context, PlanDto plan) {
    final theme = Theme.of(context);
    final candidate = _review;
    final review = candidate?.request == _requestFor(plan) ? candidate : null;
    final upgrade = review?.route == PurchaseRouteKind.upgrade;
    final quote = review?.quote;
    final credit = ref.watch(creditProvider).asData?.value;
    final honesty = quote == null
        ? null
        : creditHonesty(
            purchaseBalanceCents: credit?.purchaseBalanceCents ?? 0,
            creditAllowed: quote.creditAllowed,
            priceAfterDiscountCents: quote.priceAfterDiscountCents,
          );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            appLocalizations.vPurchaseReviewTitle,
            key: _reviewKey,
            style: theme.textTheme.titleLarge,
          ),
          Text(localizedPlanName(plan.id, plan.name)),
          if (review != null)
            Text(switch (review.route) {
              null => appLocalizations.vPurchaseIndependentHint,
              PurchaseRouteKind.renewal =>
                appLocalizations.vPurchaseRenewalTiming,
              PurchaseRouteKind.queued => appLocalizations.vPurchaseQueueTiming,
              PurchaseRouteKind.upgrade =>
                appLocalizations.vPurchaseUpgradeTiming,
              _ => appLocalizations.vPurchaseFirstTiming,
            }),
          if (_showCoupon) ...[
            const SizedBox(height: 10),
            TextField(
              key: const Key('promotion_code_field'),
              controller: _coupon,
              enabled: !_submitting,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: appLocalizations.vPromotionCodeHint,
                errorText: _couponError,
              ),
              onChanged: (_) =>
                  setState(() => _resetReview(clearSelection: false)),
              onSubmitted: (_) => _prepareReview(plan),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (ref.watch(myPromotionsProvider).value?.supported == true)
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const VerstroMyPromotionsPage(),
                            ),
                          ),
                    child: Text(appLocalizations.vPromotionMyEntryTitle),
                  ),
                TextButton(
                  key: const Key('promotion_apply_button'),
                  onPressed: _submitting || _preparing
                      ? null
                      : () => _prepareReview(plan),
                  child: Text(appLocalizations.vPromotionApply),
                ),
              ],
            ),
          ] else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: _submitting
                    ? null
                    : () => setState(() => _showCoupon = true),
                child: Text(appLocalizations.vPromotionCodeHint),
              ),
            ),
          if (_preparing) const Center(child: ActivityIndicator()),
          if (quote != null)
            PromotionQuoteBreakdownCard(quote: quote, honesty: honesty)
          else if (review != null && !upgrade)
            _PromotionAmountRow(
              label: appLocalizations.vPromotionQuoteBase,
              value: '\$${plan.priceUsd} USD',
            ),
          if (review != null && !upgrade) ...[
            const SizedBox(height: 6),
            Text(
              appLocalizations.vPurchasePaymentEstimate,
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ),
          const SizedBox(height: 8),
          if (review == null && !_preparing)
            OutlinedButton(
              onPressed: _submitting ? null : () => _prepareReview(plan),
              child: Text(appLocalizations.vPlanRetry),
            )
          else if (review != null)
            FilledButton(
              key: const Key('confirm-plan-order'),
              onPressed: _submitting ? null : () => _confirmOrder(plan, review),
              child: _submitting && ModalRoute.isCurrentOf(context) != false
                  ? const SizedBox.square(
                      dimension: 20,
                      child: ActivityIndicator(),
                    )
                  : Text(
                      upgrade
                          ? appLocalizations.vPurchasePreviewUpgrade
                          : appLocalizations.vPurchaseConfirmOrder,
                    ),
            ),
        ],
      ),
    );
  }
}

class PromotionQuoteBreakdownCard extends StatelessWidget {
  final PromotionQuoteDto quote;
  final CreditHonesty? honesty;

  const PromotionQuoteBreakdownCard({
    super.key,
    required this.quote,
    this.honesty,
  });

  String _usd(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: appLocalizations.vPromotionTitle,
      child: Card(
        key: const Key('promotion_quote_breakdown'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _PromotionAmountRow(
                label: appLocalizations.vPromotionQuoteBase,
                value: _usd(quote.basePriceCents),
              ),
              if (quote.discountCents > 0)
                _PromotionAmountRow(
                  label: appLocalizations.vPromotionQuoteDiscount,
                  value: '−${_usd(quote.discountCents)}',
                ),
              const Divider(),
              _PromotionAmountRow(
                label: honesty?.showPreviewDeduction == true
                    ? appLocalizations.vPromotionQuoteAfter
                    : appLocalizations.vPromotionCreditPreview,
                value: _usd(quote.priceAfterDiscountCents),
                emphasized: true,
              ),
              if (honesty?.showBlockedNote == true)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    appLocalizations.vPromotionCreditBlocked,
                    textAlign: TextAlign.center,
                  ),
                ),
              if (honesty?.showPreviewDeduction == true) ...[
                _PromotionAmountRow(
                  label: appLocalizations.vPayCreditAppliedLabel,
                  value: '−${_usd(honesty!.previewCreditCents)}',
                ),
                _PromotionAmountRow(
                  label: appLocalizations.vPromotionCreditPreview,
                  value: _usd(honesty!.previewPayableCents),
                  emphasized: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PromotionAmountRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const _PromotionAmountRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'monospace',
            fontWeight: emphasized ? FontWeight.bold : null,
          ),
        ),
      ],
    ),
  );
}

class _PlanChoice extends StatelessWidget {
  const _PlanChoice({
    required this.plan,
    required this.selected,
    required this.onSelect,
  });

  final PlanDto plan;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final price = double.tryParse(plan.priceUsd);
    final months = plan.durationDays / 30;
    return Semantics(
      selected: selected,
      child: Card(
        elevation: 0,
        color: selected
            ? Color.alphaBlend(
                scheme.primary.withValues(alpha: 0.10),
                scheme.surface,
              )
            : null,
        shape: selected
            ? AppShape.lg.copyWith(side: BorderSide(color: scheme.primary))
            : AppShape.lg,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('plan_pick_${plan.id}'),
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 2,
                        children: [
                          Text(
                            localizedPlanName(plan.id, plan.name),
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            '\$${plan.priceUsd} USD',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        children: [
                          Text(
                            appLocalizations.vPlanDurationDays(
                              plan.durationDays,
                            ),
                          ),
                          Text(
                            appLocalizations.vPlanTraffic(
                              entitlementBytes(plan.trafficLimitBytes),
                            ),
                          ),
                          if (plan.maxDevices > 0)
                            Text(
                              appLocalizations.vPlanMaxDevices(plan.maxDevices),
                            ),
                        ],
                      ),
                      if (months > 1.5 && price != null)
                        Text(
                          appLocalizations.vPlanPerMonthHint(
                            (price / months).toStringAsFixed(2),
                          ),
                        ),
                      if (plan.partnerPrice)
                        Text(appLocalizations.vPlanPartnerPriceLabel),
                      if (!plan.purchaseAvailable)
                        Text(appLocalizations.vPlanPartnerSalesPaused),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorRetry({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: Text(appLocalizations.vPlanRetry),
            ),
          ],
        ),
      ),
    );
  }
}
