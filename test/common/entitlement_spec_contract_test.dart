import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/entitlement_spec_contract.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final golden =
      jsonDecode(
            File(
              '../docs/contracts/entitlement-spec-v1-golden.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;

  for (final rawVector in golden['valid'] as List<dynamic>) {
    final vector = rawVector as Map<String, dynamic>;
    test('${vector['name']} 生成跨语言一致的 canonical JSON 与 hash', () {
      final spec = EntitlementSpecContract.parse(vector['spec']);
      expect(spec.toCanonicalJson(), vector['canonical_json']);
      expect(hashEntitlementSpec(spec), vector['sha256']);
    });
  }

  for (final rawVector in golden['invalid'] as List<dynamic>) {
    final vector = rawVector as Map<String, dynamic>;
    test('${vector['name']} 以稳定错误码 fail closed', () {
      expect(
        () => EntitlementSpecContract.parse(vector['raw']),
        throwsA(
          isA<EntitlementSpecContractException>().having(
            (error) => error.code,
            'code',
            vector['error_code'],
          ),
        ),
      );
    });
  }

  test('价格、状态和 lease 等非权益字段不能混入 hash 输入', () {
    final first = Map<String, dynamic>.from(
      (golden['valid'] as List<dynamic>).first['spec'] as Map<String, dynamic>,
    )..['price_cents'] = 900;
    expect(
      () => EntitlementSpecContract.parse(first),
      throwsA(isA<EntitlementSpecContractException>()),
    );
  });
}
