import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/flex_local_models.dart';
import '../providers/flex_local_provider.dart';

// 展示记录余额，不把远端技术租约/本机 TUN 当作商业到期或服务证明。
class FlexLocalCard extends ConsumerWidget {
  const FlexLocalCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(flexLocalPreviewProvider)) return const SizedBox.shrink();
    final state = ref.watch(flexLocalDataProvider);
    // 加载/失败即撤销旧展示，不能读取 AsyncLoading 保留的前一账户值。
    final data = state.isLoading || state.hasError ? null : state.value;
    final quote = FlexLocalQuote.parse(data?.quote, DateTime.now());
    final rows = FlexLocalBalance.parsePage(data?.canonical);
    final history = FlexLocalOrdersPage.parse(data?.orders);
    final locale = Localizations.maybeLocaleOf(context);
    final lang = locale?.languageCode;
    final t = lang == 'en'
        ? _en
        : (locale?.scriptCode == 'Hant' ||
              ['TW', 'HK'].contains(locale?.countryCode))
        ? _hant
        : _zh;
    return Card(
      key: const ValueKey('flex-local-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t[0], style: Theme.of(context).textTheme.titleMedium),
            Text(t[1]),
            Text(
              quote == null
                  ? t[2]
                  : '${t[3]}: ${quote.quota} / ${quote.price} · ${t[22]}: ${quote.expiresAt.toIso8601String()}',
            ),
            Text(t[4]),
            Text(t[5]),
            if (rows == null)
              Text(t[12])
            else if (rows.isEmpty)
              Text(t[11])
            else
              for (final r in rows) ...[
                const Divider(),
                Text(
                  '${r.ref} [${t[16 + _states.indexOf(r.state)]}] · ${t[6]}: ${flexLocalBytes(r.available)}',
                ),
                Text(
                  '${t[7]}: ${flexLocalBytes(r.reserved)} · ${t[8]}: ${flexLocalBytes(r.consumed)}',
                ),
                if (r.available == BigInt.zero)
                  Text(r.reserved > BigInt.zero ? t[9] : t[10]),
                Text('${t[13]}: ${r.asOf.toUtc().toIso8601String()}'),
              ],
            const Divider(),
            FlexOrderHistorySection(
              history: history,
              onPage: (afterID) =>
                  ref.read(flexLocalCursorProvider.notifier).show(afterID),
            ),
            Text(t[14]),
            const SizedBox(height: 12),
            FilledButton(onPressed: null, child: Text(t[15])),
          ],
        ),
      ),
    );
  }
}

class FlexAccountHistoryCard extends ConsumerWidget {
  const FlexAccountHistoryCard({super.key, this.onOrder});
  final ValueChanged<String>? onOrder;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(flexAccountHistoryProvider);
    return FlexOrderHistorySection(
      onOrder: onOrder,
      history: state.isLoading || state.hasError ? null : state.value,
      onPage: (afterID) =>
          ref.read(flexAccountHistoryCursorProvider.notifier).show(afterID),
    );
  }
}

class FlexOrderHistorySection extends StatelessWidget {
  const FlexOrderHistorySection({
    super.key,
    required this.history,
    required this.onPage,
    this.onOrder,
  });
  final FlexLocalOrdersPage? history;
  final ValueChanged<String?> onPage;
  final ValueChanged<String>? onOrder;
  @override
  Widget build(BuildContext context) {
    final history = this.history;
    final locale = Localizations.maybeLocaleOf(context),
        lang = locale?.languageCode;
    final t = lang == 'en'
        ? _en
        : (locale?.scriptCode == 'Hant' ||
              ['TW', 'HK'].contains(locale?.countryCode))
        ? _hant
        : _zh;
    final rt = lang == 'en'
        ? _recoveryEn
        : (locale?.scriptCode == 'Hant' ||
              ['TW', 'HK'].contains(locale?.countryCode))
        ? _recoveryHant
        : _recoveryZh;
    String tr(String key) => rt[key]!;
    String orderStatus(FlexLocalOrder o) => o.acceptance != null
        ? t[16 + _states.indexOf(o.acceptance!)]
        : o.status == 'expired'
        ? tr('window')
        : o.status == 'cancelled'
        ? tr('cancelled')
        : ['created', 'waiting'].contains(o.status)
        ? tr('waiting')
        : tr('record');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('title'), style: Theme.of(context).textTheme.titleSmall),
        if (history == null)
          Text(tr('unavailable'))
        else ...[
          if (history.rows.isEmpty) Text(tr('empty')),
          for (final o in history.rows) ...[
            Text("${tr('order')} #${o.id} · ${orderStatus(o)}"),
            if (o.paymentAvailable && onOrder != null)
              TextButton(
                onPressed: () => onOrder!(o.id),
                child: Text(
                  lang == 'en'
                      ? 'Payment and fulfillment'
                      : (t == _hant ? '付款與履約' : '付款与履约'),
                ),
              ),
            if (o.review) Text(tr('review')),
            if (o.unaccepted != null) Text(tr('unaccepted_${o.unaccepted}')),
            for (final state in o.accepted) Text(tr('accepted_$state')),
            for (final state in o.incoming) Text(tr('incoming_$state')),
          ],
          Text("${tr('asOf')}: ${history.asOf.toUtc().toIso8601String()}"),
          if (history.next != null) Text(tr('more')),
        ],
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              key: const ValueKey('flex-orders-recent'),
              onPressed: () => onPage(null),
              child: Text(tr('recent')),
            ),
            if (history?.next != null)
              TextButton(
                key: const ValueKey('flex-orders-older'),
                onPressed: () => onPage(history!.next),
                child: Text(tr('older')),
              ),
          ],
        ),
      ],
    );
  }
}

const _zh = [
  'Flex 流量包',
  '本地开发候选 · 尚未开放购买',
  '尚未接入可信数据',
  '研究报价记录',
  '用完为止 · 不按月清零',
  '设备与并发限制尚未确认',
  '可用记录余额',
  '冻结',
  '已用',
  '全部剩余流量已冻结',
  '流量已耗尽',
  '没有 Flex 权益记录',
  '余额暂不可用',
  '记录截至',
  '非连接证明；不代表服务已可用',
  '购买尚未开放',
  '已接受',
  '等待激活',
  '权益已入账',
  '已结束',
  '待复核',
  '已撤销',
  '报价失效时间（不是流量到期）',
];
const _en = [
  'Flex traffic pack',
  'Local candidate · sales closed',
  'Trusted data is not connected',
  'Research quote record',
  'Until exhausted · no monthly reset',
  'Device and concurrency limits are unconfirmed',
  'Recorded available balance',
  'Reserved',
  'Consumed',
  'All remaining traffic is reserved',
  'Traffic exhausted',
  'No Flex entitlement records',
  'Balance unavailable',
  'Recorded as of',
  'Not proof of connection or service availability',
  'Purchases unavailable',
  'Accepted',
  'Awaiting activation',
  'Entitlement recorded',
  'Completed',
  'Review required',
  'Revoked',
  'Quote expires (not traffic expiry)',
];
const _hant = [
  'Flex 流量包',
  '本地開發候選 · 尚未開放購買',
  '尚未接入可信資料',
  '研究報價紀錄',
  '用完為止 · 不按月清零',
  '裝置與並行限制尚未確認',
  '可用紀錄餘額',
  '凍結',
  '已用',
  '全部剩餘流量已凍結',
  '流量已耗盡',
  '沒有 Flex 權益紀錄',
  '餘額暫不可用',
  '紀錄截至',
  '非連線證明；不代表服務已可用',
  '購買尚未開放',
  '已接受',
  '等待啟用',
  '權益已入帳',
  '已結束',
  '待複核',
  '已撤銷',
  '報價失效時間（不是流量到期）',
];

const _states = [
  'accepted',
  'activation_pending',
  'active',
  'completed',
  'review_required',
  'revoked',
];

const _recoveryZh = {
  'accepted_reserved': '权益退款：剩余流量已冻结，等待截止核对',
  'accepted_reserved_review': '权益退款：冻结已转人工复核，未释放义务',
  'accepted_cutoff_pending': '权益退款：等待消费截止证明',
  'accepted_cutoff_unknown': '权益退款：消费截止结果未知，继续冻结',
  'accepted_payout_pending': '权益退款：等待原路出款',
  'accepted_payout_unknown': '权益退款：出款结果未知，请勿重复操作',
  'accepted_completed': '权益退款已原路完成',
  'accepted_consumed': '权益退款：款项已由实际消费抵减，无退款出款',

  'title': '付款及恢复记录',
  'unavailable': '恢复记录暂不可用',
  'empty': '没有订单记录',
  'review': '付款待核对，请通过 feedback@verstro.com 联系支持，勿重复付款',
  'unaccepted_payout_pending': '未接受付款：等待原路退款',
  'unaccepted_payout_unknown': '未接受付款：退款结果未知，已保留义务',
  'unaccepted_completed': '未接受付款已原路退回',
  'incoming_payout_pending': '异常入款：等待原路返还',
  'incoming_payout_unknown': '异常入款：返还结果未知，请勿重复操作',
  'incoming_completed': '异常入款已原路退回',
  'older': '较早订单',
  'recent': '近期订单',
  'more': '此页未包含更早订单，可继续读取',
  'order': '订单',
  'window': '付款窗口已结束（不是流量到期）',
  'record': '付款处理记录',
  'waiting': '订单记录（当前候选不可付款）',
  'cancelled': '订单已取消',
  'asOf': '读取记录时间',
};
const _recoveryEn = {
  'accepted_reserved':
      'Entitlement refund: traffic reserved; cutoff review pending',
  'accepted_reserved_review':
      'Entitlement refund: reservation needs review; obligations retained',
  'accepted_cutoff_pending':
      'Entitlement refund: consumption cutoff proof pending',
  'accepted_cutoff_unknown':
      'Entitlement refund: cutoff result unknown; reservation retained',
  'accepted_payout_pending':
      'Entitlement refund: original-source payout pending',
  'accepted_payout_unknown':
      'Entitlement refund: payout result unknown; do not repeat',
  'accepted_completed': 'Entitlement refund returned to original source',
  'accepted_consumed':
      'Entitlement refund offset by actual consumption; no payout',

  'title': 'Payment and recovery records',
  'unavailable': 'Recovery records unavailable',
  'empty': 'No order records',
  'review':
      'Payment needs review. Contact feedback@verstro.com; do not pay again.',
  'unaccepted_payout_pending':
      'Unaccepted payment: original-source refund pending',
  'unaccepted_payout_unknown':
      'Unaccepted payment: refund result unknown; obligations retained',
  'unaccepted_completed': 'Unaccepted payment returned to original source',
  'incoming_payout_pending': 'Unmatched incoming payment: return pending',
  'incoming_payout_unknown':
      'Unmatched incoming payment: return result unknown; do not repeat',
  'incoming_completed':
      'Unmatched incoming payment returned to original source',
  'older': 'Older orders',
  'recent': 'Recent orders',
  'more': 'Earlier orders are not included on this page',
  'order': 'Order',
  'window': 'Payment window ended (not traffic expiry)',
  'record': 'Payment processing record',
  'waiting': 'Order record (candidate is not payable)',
  'cancelled': 'Order cancelled',
  'asOf': 'Records read at',
};
const _recoveryHant = {
  'accepted_reserved': '權益退款：剩餘流量已凍結，等待截止核對',
  'accepted_reserved_review': '權益退款：凍結已轉人工複核，未釋放義務',
  'accepted_cutoff_pending': '權益退款：等待消費截止證明',
  'accepted_cutoff_unknown': '權益退款：消費截止結果未知，繼續凍結',
  'accepted_payout_pending': '權益退款：等待原路出款',
  'accepted_payout_unknown': '權益退款：出款結果未知，請勿重複操作',
  'accepted_completed': '權益退款已原路完成',
  'accepted_consumed': '權益退款：款項已由實際消費抵減，無退款出款',

  'title': '付款及恢復紀錄',
  'unavailable': '恢復紀錄暫不可用',
  'empty': '沒有訂單紀錄',
  'review': '付款待核對，請透過 feedback@verstro.com 聯絡支援，勿重複付款',
  'unaccepted_payout_pending': '未接受付款：等待原路退款',
  'unaccepted_payout_unknown': '未接受付款：退款結果未知，已保留義務',
  'unaccepted_completed': '未接受付款已原路退回',
  'incoming_payout_pending': '異常入款：等待原路返還',
  'incoming_payout_unknown': '異常入款：返還結果未知，請勿重複操作',
  'incoming_completed': '異常入款已原路退回',
  'older': '較早訂單',
  'recent': '近期訂單',
  'more': '此頁未包含更早訂單，可繼續讀取',
  'order': '訂單',
  'window': '付款窗口已結束（不是流量到期）',
  'record': '付款處理紀錄',
  'waiting': '訂單紀錄（目前候選不可付款）',
  'cancelled': '訂單已取消',
  'asOf': '讀取紀錄時間',
};
