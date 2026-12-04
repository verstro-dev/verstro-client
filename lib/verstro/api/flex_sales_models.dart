import 'flex_local_models.dart';

bool _id(dynamic x) =>
    x is String &&
    RegExp(r'^[1-9][0-9]{0,18}$').hasMatch(x) &&
    BigInt.parse(x) <= BigInt.parse('9223372036854775807');
bool _hash(dynamic x) =>
    x is String && RegExp(r'^[0-9a-f]{64}$').hasMatch(x) && x != '0' * 64;
bool _terms(Map p) =>
    _id(p['approval_id']) &&
    _hash(p['sale_hash']) &&
    _hash(p['terms_hash']) &&
    p['terms_version'] is String &&
    (p['terms_version'] as String).trim().length >= 8 &&
    p['terms_url'] == 'https://verstro.com/terms';
BigInt _micro(dynamic x) {
  if (x is! String || !RegExp(r'^(0|[1-9][0-9]{0,18})$').hasMatch(x)) {
    throw const FormatException();
  }
  final n = BigInt.parse(x);
  if (n > BigInt.parse('9223372036854775807')) throw const FormatException();
  return n;
}

String flexMicros(BigInt n) {
  final unit = BigInt.from(1000000);
  final tail = (n % unit)
      .toString()
      .padLeft(6, '0')
      .replaceFirst(RegExp(r'0+$'), '')
      .padRight(2, '0');
  return '${n ~/ unit}.$tail';
}

class FlexSaleOffer {
  const FlexSaleOffer._(this.raw, this.expiresAt);
  final Map<String, dynamic> raw;
  final DateTime expiresAt;
  static FlexSaleOffer? parse(Map<String, dynamic>? p, DateTime now) {
    try {
      if (p == null ||
          p['schema_version'] != 1 ||
          !_terms(p) ||
          p['registered_device_mode'] != 'no_numeric_limit' ||
          p['concurrent_session_mode'] != 'no_numeric_limit' ||
          p['candidate'] is! Map<String, dynamic> ||
          p['candidate']['product_id'] != 'flex-100gib' ||
          FlexLocalQuote.parse(p['candidate'], now) == null ||
          p['expires_at'] is! int) {
        return null;
      }
      final expiry = DateTime.fromMillisecondsSinceEpoch(
            p['expires_at'] * 1000,
            isUtc: true,
          ),
          issued = DateTime.fromMillisecondsSinceEpoch(
            p['candidate']['issued_at'] * 1000,
            isUtc: true,
          );
      if (!expiry.isAfter(now) ||
          expiry.isAfter(issued.add(const Duration(seconds: 60))) ||
          p['expires_at'] > p['candidate']['expires_at']) {
        return null;
      }
      return FlexSaleOffer._(Map.unmodifiable(p), expiry);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> request(String key) {
    final q = raw['candidate'];
    return {
      'schema_version': 2,
      'product_id': 'flex-100gib',
      'expected_product_version_id': q['product_version_id'],
      'expected_spec_hash': q['entitlement_spec_hash'],
      'expected_price_cents': 990,
      'quote_issued_at': q['issued_at'],
      'quote_expires_at': q['expires_at'],
      'quote_hash': q['quote_hash'],
      'idempotency_key': key,
      'approval_id': raw['approval_id'],
      'sale_hash': raw['sale_hash'],
      'sale_expires_at': raw['expires_at'],
      'accepted_terms_hash': raw['terms_hash'],
    };
  }
}

class FlexPaymentDetail {
  const FlexPaymentDetail._(
    this.id,
    this.status,
    this.payable,
    this.address,
    this.amount,
    this.received,
    this.remaining,
    this.expiresAt,
    this.termsURL,
  );
  final String id, status, amount, received, remaining, termsURL;
  final String? address;
  final bool payable;
  final DateTime expiresAt;
  static FlexPaymentDetail? parse(Map<String, dynamic>? r, DateTime now) {
    try {
      if (r == null ||
          !_id(r['order_id']) ||
          r['payment'] is! Map ||
          r['payment_available'] != true ||
          r['payable'] is! bool ||
          !const [
            'created',
            'waiting',
            'partially_paid',
            'confirming',
            'paid',
            'confirmed',
            'finished',
            'expired',
            'cancelled',
          ].contains(r['status'])) {
        return null;
      }
      final p = r['payment'] as Map, q = r['quote'];
      if (p['schema_version'] != 1 ||
          !_terms(p) ||
          p['network'] != 'tron-mainnet' ||
          p['token_contract'] != 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t' ||
          p['payable'] is! bool ||
          r['payable'] != p['payable'] ||
          q is! Map ||
          q['product_id'] != 'flex-100gib' ||
          q['price_cents'] != 990 ||
          q['traffic_quota_bytes'] != '107374182400' ||
          r['final_amount_cents'] is! int) {
        return null;
      }
      final total = _micro(p['amount_micros']),
          received = _micro(p['received_micros']),
          remaining = _micro(p['remaining_micros']),
          expiry = DateTime.parse(p['expires_at']);
      if (total < BigInt.from(9900000) ||
          total > BigInt.from(10890000) ||
          total != BigInt.from(r['final_amount_cents']) * BigInt.from(10000) ||
          remaining != (total > received ? total - received : BigInt.zero)) {
        return null;
      }
      final payable = p['payable'] as bool, address = p['deposit_address'];
      if (payable) {
        if (r['payment_review_required'] != false ||
            !r.containsKey('grant_id') ||
            r['grant_id'] != null ||
            !r.containsKey('acceptance_state') ||
            r['acceptance_state'] != null ||
            !r.containsKey('unaccepted_refund_state') ||
            r['unaccepted_refund_state'] != null ||
            r['accepted_refund_states'] is! List ||
            (r['accepted_refund_states'] as List).isNotEmpty ||
            r['incoming_return_states'] is! List ||
            !(r['incoming_return_states'] as List).every(
              (s) => s == 'completed',
            )) {
          return null;
        }
        if (!const [
              'created',
              'waiting',
              'partially_paid',
            ].contains(r['status']) ||
            !expiry.isAfter(now) ||
            remaining <= BigInt.zero ||
            address is! String ||
            !RegExp(r'^T[1-9A-HJ-NP-Za-km-z]{33}$').hasMatch(address)) {
          return null;
        }
      } else if (address != null) {
        return null;
      }
      return FlexPaymentDetail._(
        r['order_id'],
        r['status'],
        payable,
        address,
        flexMicros(total),
        flexMicros(received),
        flexMicros(remaining),
        expiry,
        p['terms_url'],
      );
    } catch (_) {
      return null;
    }
  }
}
