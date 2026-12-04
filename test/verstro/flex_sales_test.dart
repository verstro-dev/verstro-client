import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/api/flex_sales_models.dart';

// Public mainnet USDT contract; never a credential.
const tronUSDTContract = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t';

final now = DateTime.utc(2026, 10, 19);
Map<String, dynamic> offer() {
  final q =
      (jsonDecode(
                File(
                  'test/verstro/support/flex_local_snapshot.json',
                ).readAsStringSync(),
              )['quote']
              as Map)
          .cast<String, dynamic>();
  q['product_id'] = 'flex-100gib';
  q['issued_at'] = now.millisecondsSinceEpoch ~/ 1000 - 1;
  q['expires_at'] = now.millisecondsSinceEpoch ~/ 1000 + 59;
  return {
    'schema_version': 1,
    'candidate': q,
    'approval_id': '1',
    'sale_hash': 'a' * 64,
    'expires_at': now.millisecondsSinceEpoch ~/ 1000 + 30,
    'terms_version': 'isolated-terms',
    'terms_hash': 'b' * 64,
    'terms_url': 'https://verstro.com/terms',
    'registered_device_mode': 'no_numeric_limit',
    'concurrent_session_mode': 'no_numeric_limit',
  };
}

Map<String, dynamic> payment() => {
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
  'quote': offer()['candidate'],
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
    'expires_at': now.add(const Duration(minutes: 4)).toIso8601String(),
    'payable': true,
  },
};
void main() {
  test('guarded payment state cannot expose an active address', () {
    for (final change in <void Function(Map<String, dynamic>)>[
      (r) => r['payment_available'] = false,
      (r) => r['payment_review_required'] = true,
      (r) => r['grant_id'] = '2',
      (r) => r['unaccepted_refund_state'] = 'payout_unknown',
      (r) => r['accepted_refund_states'] = ['cutoff_unknown'],
      (r) => r['incoming_return_states'] = ['payout_pending'],
    ]) {
      final r = payment();
      change(r);
      expect(FlexPaymentDetail.parse(r, now), isNull);
    }
  });

  test(
    'sale wrapper validates approval, candidate and explicit device policy',
    () {
      expect(FlexSaleOffer.parse(offer(), now), isNotNull);
      for (final key in [
        'approval_id',
        'sale_hash',
        'terms_hash',
        'terms_url',
        'registered_device_mode',
        'concurrent_session_mode',
      ]) {
        final q = offer()..[key] = 'invalid';
        expect(FlexSaleOffer.parse(q, now), isNull, reason: key);
      }
      final q = offer()
        ..['expires_at'] =
            now.add(const Duration(minutes: 2)).millisecondsSinceEpoch ~/ 1000;
      expect(FlexSaleOffer.parse(q, now), isNull);
      expect(
        FlexSaleOffer.parse(offer(), now.add(const Duration(minutes: 1))),
        isNull,
      );
    },
  );
  test(
    'exact remaining micros are separate from total identification principal',
    () {
      final p = FlexPaymentDetail.parse(payment(), now);
      expect(p, isNotNull);
      expect(p!.amount, '9.97');
      expect(p.remaining, '1.00');
      expect(p.payable, isTrue);
      for (final key in [
        'remaining_micros',
        'token_contract',
        'network',
        'deposit_address',
      ]) {
        final raw = payment();
        raw['payment'][key] = 'invalid';
        expect(FlexPaymentDetail.parse(raw, now), isNull, reason: key);
      }
      final raw = payment();
      raw['payment']['remaining_micros'] = '9970000';
      expect(FlexPaymentDetail.parse(raw, now), isNull);
      expect(
        FlexPaymentDetail.parse(payment(), now.add(const Duration(minutes: 5))),
        isNull,
      );
    },
  );
  test('closed or expired detail preserves recovery and withholds address', () {
    final raw = payment()..['payable'] = false;
    raw['payment']['payable'] = false;
    raw['payment'].remove('deposit_address');
    expect(
      FlexPaymentDetail.parse(raw, now.add(const Duration(minutes: 5))),
      isNotNull,
    );
    raw['payment']['deposit_address'] = 'TJRabPrwbZy45sbavfcjinPJC18kjpRTv8';
    expect(FlexPaymentDetail.parse(raw, now), isNull);
  });
}
