// 销售关闭的展示合同；不持有付款地址、订单 writer 或技术租约。
class FlexLocalData {
  const FlexLocalData({this.quote, this.canonical, this.orders});
  final Map<String, dynamic>? quote;
  final Map<String, dynamic>? canonical;
  final Map<String, dynamic>? orders;
}

BigInt _bytes(dynamic value) {
  if (value is! String || !RegExp(r'^(0|[1-9][0-9]{0,18})$').hasMatch(value)) {
    throw const FormatException('Invalid bytes');
  }
  final n = BigInt.parse(value);
  if (n > BigInt.parse('9223372036854775807')) {
    throw const FormatException('Bytes overflow');
  }
  return n;
}

DateTime _date(dynamic value) {
  if (value is! String) throw const FormatException('Missing date');
  return DateTime.parse(value);
}

String flexLocalBytes(BigInt n) {
  for (var power = 3; power > 0; power--) {
    final divisor = BigInt.from(1024).pow(power);
    if (n < divisor) continue;
    final whole = n ~/ divisor;
    final fraction = (n % divisor * BigInt.from(1000) ~/ divisor)
        .toString()
        .padLeft(3, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    final unit = const ['B', 'KiB', 'MiB', 'GiB'][power];
    return '$whole${fraction.isEmpty ? '' : '.$fraction'} $unit';
  }
  return '$n B';
}

String flexLocalExactBytes(BigInt n) =>
    '${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')} B';

class FlexLocalQuote {
  const FlexLocalQuote._(this.expiresAt);
  final DateTime expiresAt;
  String get price => '9.90 USDT';
  String get quota => '100 GiB';
  static FlexLocalQuote? parse(Map<String, dynamic>? q, DateTime now) {
    try {
      if (q == null ||
          q['local_only'] != true ||
          q['purchase_enabled'] != false ||
          q['product_kind'] != 'flex_traffic' ||
          q['product_id'] is! String ||
          (q['product_id'] as String).trim().isEmpty ||
          ![
            'product_version_id',
            'plan_release_version',
            'entitlement_spec_id',
          ].every((k) => q[k] is int && q[k] > 0 && q[k] <= 9007199254740991) ||
          !['entitlement_spec_hash', 'quote_hash'].every(
            (k) => q[k] is String && RegExp(r'^[0-9a-f]{64}$').hasMatch(q[k]),
          ) ||
          q['price_cents'] is! int ||
          q['price_cents'] != 990 ||
          q['currency'] != 'USDT' ||
          _bytes(q['traffic_quota_bytes']) !=
              BigInt.from(100) * BigInt.from(1024).pow(3) ||
          q['validity']['mode'] != 'until_exhausted' ||
          q['access_policy']['tier'] != 'standard' ||
          !q['access_policy'].containsKey('registered_device_limit') ||
          q['access_policy']['registered_device_limit'] != null ||
          !q['access_policy'].containsKey('concurrent_session_limit') ||
          q['access_policy']['concurrent_session_limit'] != null ||
          q['access_policy']['manual_node_selection'] != false ||
          q['credit_applied_cents'] != 0 ||
          q['issued_at'] is! int ||
          q['issued_at'] <= 0 ||
          q['issued_at'] > 9007199254740991 ||
          q['expires_at'] is! int ||
          q['expires_at'] <= 0 ||
          q['expires_at'] > 9007199254740991 ||
          q['issued_at'] * 1000 > now.millisecondsSinceEpoch ||
          q['expires_at'] * 1000 <= now.millisecondsSinceEpoch ||
          q['expires_at'] <= q['issued_at'] ||
          q['expires_at'] - q['issued_at'] > 300) {
        return null;
      }
      return FlexLocalQuote._(
        DateTime.fromMillisecondsSinceEpoch(
          q['expires_at'] * 1000,
          isUtc: true,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}

class FlexLocalBalance {
  const FlexLocalBalance._(
    this.ref,
    this.available,
    this.reserved,
    this.consumed,
    this.asOf,
    this.state,
  );
  final String ref, state;
  final BigInt available, reserved, consumed;
  final DateTime asOf;
  static List<FlexLocalBalance>? parsePage(Map<String, dynamic>? page) {
    try {
      if (page == null ||
          page['schema_version'] != 1 ||
          page['status'] != 'complete' ||
          !page.containsKey('next_cursor') ||
          page['next_cursor'] != null) {
        return null;
      }
      final asOf = _date(page['as_of']);
      final sec = page['canonical_records'];
      if (sec is! Map ||
          !['known', 'empty'].contains(sec['state']) ||
          sec['value'] is! List) {
        return null;
      }
      final refs = <String>{}, rows = <FlexLocalBalance>[];
      for (final r in sec['value']) {
        if (r['spec']['state'] != 'known' || r['spec']['value'] is! Map) {
          return null;
        }
        if (r['spec']['value']['mode'] != 'traffic_only') continue;
        if (r['ref'] is! String ||
            !RegExp(r'^canonical:[1-9][0-9]*$').hasMatch(r['ref']) ||
            !refs.add(r['ref']) ||
            ![
              'accepted',
              'activation_pending',
              'active',
              'completed',
              'review_required',
              'revoked',
            ].contains(r['acceptance_state']) ||
            r['commercial_validity']['mode'] != 'until_exhausted' ||
            !r['commercial_validity'].containsKey('expires_at') ||
            r['commercial_validity']['expires_at'] != null ||
            r['balance']['state'] != 'known' ||
            r['balance']['freshness'] != 'recorded' ||
            _date(r['balance']['evidence_as_of']).isAfter(asOf)) {
          return null;
        }
        final b = r['balance']['value'];
        final quota = _bytes(b['effective_quota_bytes']),
            consumed = _bytes(b['consumed_bytes']),
            reserved = _bytes(b['reserved_bytes']),
            available = _bytes(b['available_bytes']);
        _bytes(b['base_quota_bytes']);
        _bytes(b['overflow_bytes']);
        _bytes(b['expired_review_count']);
        final remaining = quota > consumed ? quota - consumed : BigInt.zero;
        if (reserved > remaining || available != remaining - reserved) {
          return null;
        }
        rows.add(
          FlexLocalBalance._(
            r['ref'],
            available,
            reserved,
            consumed,
            asOf,
            r['acceptance_state'],
          ),
        );
      }
      return List.unmodifiable(rows);
    } catch (_) {
      return null;
    }
  }
}

class FlexLocalOrder {
  const FlexLocalOrder(
    this.id,
    this.status,
    this.acceptance,
    this.unaccepted,
    this.accepted,
    this.incoming,
    this.review, [
    this.paymentAvailable = false,
  ]);
  final String id, status;
  final String? acceptance, unaccepted;
  final List<String> accepted, incoming;
  final bool review;
  final bool paymentAvailable;
}

class FlexLocalOrdersPage {
  const FlexLocalOrdersPage._(this.rows, this.next, this.asOf);
  final List<FlexLocalOrder> rows;
  final String? next;
  final DateTime asOf;
  static FlexLocalOrdersPage? parse(Map<String, dynamic>? page) {
    try {
      if (page == null ||
          page['schema_version'] != 1 ||
          page['orders'] is! List ||
          page['orders'].length > 20 ||
          !page.containsKey('next_after_id')) {
        return null;
      }
      final asOf = _date(page['as_of']);
      BigInt id(dynamic v) {
        final n = _bytes(v);
        if (n == BigInt.zero) throw const FormatException('Zero order ID');
        return n;
      }

      final rows = <FlexLocalOrder>[];
      BigInt? previous;
      for (final r in page['orders']) {
        final n = id(r['order_id']);
        if (previous != null && n >= previous) return null;
        previous = n;
        final q = r['quote'];
        if (!const [
              'created',
              'waiting',
              'confirming',
              'partially_paid',
              'paid',
              'confirmed',
              'finished',
              'expired',
              'cancelled',
            ].contains(r['status']) ||
            r['payable'] != false ||
            r['final_amount_cents'] is! int ||
            r['final_amount_cents'] < 990 ||
            r['final_amount_cents'] > 1089 ||
            q is! Map ||
            q['local_only'] != true ||
            q['purchase_enabled'] != false ||
            q['product_id'] != 'flex-100gib' ||
            q['product_kind'] != 'flex_traffic' ||
            q['price_cents'] != 990 ||
            q['currency'] != 'USDT' ||
            q['traffic_quota_bytes'] != '107374182400' ||
            q['validity']['mode'] != 'until_exhausted' ||
            !r.containsKey('grant_id') ||
            !r.containsKey('acceptance_state') ||
            (r['grant_id'] == null) != (r['acceptance_state'] == null) ||
            (r['grant_id'] != null &&
                (id(r['grant_id']) <= BigInt.zero ||
                    !const [
                      'accepted',
                      'activation_pending',
                      'active',
                      'completed',
                      'review_required',
                      'revoked',
                    ].contains(r['acceptance_state']))) ||
            !r.containsKey('unaccepted_refund_state') ||
            (r['unaccepted_refund_state'] != null &&
                !const [
                  'payout_pending',
                  'payout_unknown',
                  'completed',
                ].contains(r['unaccepted_refund_state'])) ||
            r['accepted_refund_states'] is! List ||
            r['accepted_refund_states'].length > 8 ||
            r['accepted_refund_states'].toSet().length !=
                r['accepted_refund_states'].length ||
            !(r['accepted_refund_states'] as List).every(
              (v) => const [
                'reserved',
                'reserved_review',
                'cutoff_pending',
                'cutoff_unknown',
                'payout_pending',
                'payout_unknown',
                'completed',
                'consumed',
              ].contains(v),
            ) ||
            r['incoming_return_states'] is! List ||
            r['incoming_return_states'].length > 3 ||
            r['incoming_return_states'].toSet().length !=
                r['incoming_return_states'].length ||
            !(r['incoming_return_states'] as List).every(
              (v) => const [
                'payout_pending',
                'payout_unknown',
                'completed',
              ].contains(v),
            ) ||
            r['payment_review_required'] is! bool) {
          return null;
        }
        rows.add(
          FlexLocalOrder(
            r['order_id'],
            r['status'],
            r['acceptance_state'],
            r['unaccepted_refund_state'],
            List.unmodifiable(
              (r['accepted_refund_states'] as List).cast<String>(),
            ),
            List.unmodifiable(
              (r['incoming_return_states'] as List).cast<String>(),
            ),
            r['payment_review_required'],
            r['payment_available'] == true,
          ),
        );
      }
      final next = page['next_after_id'];
      if (next != null && (rows.length != 20 || id(next) != previous)) {
        return null;
      }
      return FlexLocalOrdersPage._(
        List.unmodifiable(rows),
        next as String?,
        asOf,
      );
    } catch (_) {
      return null;
    }
  }
}
