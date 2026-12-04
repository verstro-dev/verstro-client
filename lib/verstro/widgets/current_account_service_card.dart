import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_models.dart';
import '../api/flex_local_models.dart';
import '../providers/auth_provider.dart';
import '../providers/orders_provider.dart';
import 'account_entitlements_card.dart';
import 'flex_local_card.dart';

// The authenticated server chooses Flex. No URL query or client sales flag does.
class CurrentAccountServiceCard extends ConsumerWidget {
  const CurrentAccountServiceCard({
    super.key,
    this.showPurchaseActions = true,
    this.showHistory = true,
    this.onFlexOrder,
  });
  final bool showPurchaseActions;
  final bool showHistory;
  final ValueChanged<String>? onFlexOrder;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    // The application subscription gate owns loading. Reuse it when present;
    // isolated legacy purchase surfaces do not start a second subscription query.
    if (!ref.exists(subscriptionProvider)) {
      return AccountEntitlementsCard(showPurchaseActions: showPurchaseActions);
    }
    final state = ref.watch(subscriptionProvider);
    if (auth.isLoading || auth.hasError) return const LinearProgressIndicator();
    if (auth.value?.isLoggedIn != true) return const SizedBox.shrink();
    if (state.value?.flexConnection != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlexConnectionCard(
            summary: state.isLoading || state.hasError
                ? null
                : state.value?.flexConnection,
          ),
          if (showHistory)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FlexAccountHistoryCard(onOrder: onFlexOrder),
              ),
            ),
        ],
      );
    }
    return AccountEntitlementsCard(showPurchaseActions: showPurchaseActions);
  }
}

class FlexConnectionCard extends StatelessWidget {
  const FlexConnectionCard({super.key, required this.summary});
  final FlexConnectionSummary? summary;
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final english = locale.languageCode == 'en';
    final hant =
        locale.scriptCode == 'Hant' ||
        const ['TW', 'HK'].contains(locale.countryCode);
    final t = english
        ? _en
        : hant
        ? _hant
        : _zh;
    final balance = summary?.balance;
    return Card(
      key: const ValueKey('flex-account-service'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Flex', style: Theme.of(context).textTheme.titleLarge),
            Text(t['validity']!),
            Text(t[summary?.state ?? 'unavailable']!),
            if (balance != null) ...[
              Text('${t['available']}: ${flexLocalBytes(balance.available)}'),
              Text(
                '${t['reserved']}: ${flexLocalBytes(balance.reserved)} · ${t['consumed']}: ${flexLocalBytes(balance.consumed)}',
              ),
              ExpansionTile(
                key: const ValueKey('flex-exact-usage'),
                tilePadding: EdgeInsets.zero,
                title: Text(t['exact']!),
                expandedAlignment: AlignmentDirectional.centerStart.resolve(
                  Directionality.of(context),
                ),
                children: [
                  Text(
                    '${t['available']}: ${flexLocalExactBytes(balance.available)}',
                  ),
                  Text(
                    '${t['reserved']}: ${flexLocalExactBytes(balance.reserved)}',
                  ),
                  Text(
                    '${t['consumed']}: ${flexLocalExactBytes(balance.consumed)}',
                  ),
                ],
              ),
              Text('${t['asOf']}: ${balance.asOf.toUtc().toIso8601String()}'),
            ] else
              Text(t['balanceUnknown']!),
            Text(t['record']!),
          ],
        ),
      ),
    );
  }
}

const _zh = {
  'validity': '用完为止 · 不按月清零',
  'recorded_ready': '连接资料已就绪',
  'activation_pending': '等待权益激活，连接资料暂不可用',
  'frozen': '流量已冻结，连接资料暂停提供',
  'exhausted': '流量已耗尽',
  'review_required': '账户待复核，连接资料暂停提供',
  'unavailable': '连接资料暂不可用，请稍后刷新或联系支持',
  'no_entitlement': '尚无可用 Flex 权益',
  'awaiting_payment': '订单等待付款，尚无可用权益',
  'awaiting_acceptance': '已收款，等待权益处理',
  'payment_returned': '付款已原路退回，尚无可用权益',
  'available': '可用流量',
  'reserved': '冻结',
  'consumed': '已用',
  'exact': '精确用量（字节）',
  'asOf': '账面更新时间',
  'balanceUnknown': '余额记录暂不可用',
  'record': '余额按已同步的用量更新',
};
const _en = {
  'validity': 'Until exhausted · no monthly reset',
  'recorded_ready': 'Connection details ready',
  'activation_pending': 'Awaiting activation; connection details unavailable',
  'frozen': 'Traffic reserved; connection details withheld',
  'exhausted': 'Traffic exhausted',
  'review_required': 'Account review required; connection details withheld',
  'unavailable':
      'Connection details unavailable; refresh later or contact support',
  'no_entitlement': 'No available Flex entitlement',
  'awaiting_payment': 'Order awaiting payment; no entitlement yet',
  'awaiting_acceptance': 'Payment received; entitlement processing pending',
  'payment_returned':
      'Payment returned to original source; no entitlement available',
  'available': 'Available traffic',
  'reserved': 'Reserved',
  'consumed': 'Consumed',
  'exact': 'Exact usage (bytes)',
  'asOf': 'Balance updated',
  'balanceUnknown': 'Recorded balance unavailable',
  'record': 'Balance updates as usage is synchronized',
};
const _hant = {
  'validity': '用完為止 · 不按月清零',
  'recorded_ready': '連線資料已就緒',
  'activation_pending': '等待權益啟用，連線資料暫不可用',
  'frozen': '流量已凍結，連線資料暫停提供',
  'exhausted': '流量已耗盡',
  'review_required': '帳戶待複核，連線資料暫停提供',
  'unavailable': '連線資料暫不可用，請稍後重新整理或聯絡支援',
  'no_entitlement': '尚無可用 Flex 權益',
  'awaiting_payment': '訂單等待付款，尚無可用權益',
  'awaiting_acceptance': '已收款，等待權益處理',
  'payment_returned': '付款已原路退回，尚無可用權益',
  'available': '可用流量',
  'reserved': '凍結',
  'consumed': '已用',
  'exact': '精確用量（位元組）',
  'asOf': '帳面更新時間',
  'balanceUnknown': '餘額紀錄暫不可用',
  'record': '餘額按已同步的用量更新',
};
