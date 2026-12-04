import 'dart:convert';

import 'package:crypto/crypto.dart';

const _hashDomain = 'verstro.entitlement-spec.v1\n';
const _specKeys = <String>{
  'access_profile',
  'commercial_expiry_policy',
  'consumption_priority_class',
  'entitlement_mode',
  'schema_version',
  'service_duration_seconds',
  'traffic_quota_bytes',
};
const _profileKeys = <String>{
  'concurrent_session_limit',
  'manual_node_selection',
  'registered_device_limit',
  'squad_tier',
};

final _positiveDecimal = RegExp(r'^[1-9][0-9]*$');
final _maxInt64 = BigInt.parse('9223372036854775807');

class EntitlementSpecContractException implements Exception {
  const EntitlementSpecContractException(this.code);

  final String code;

  @override
  String toString() => 'EntitlementSpecContractException($code)';
}

bool _hasExactKeys(Map<String, dynamic> value, Set<String> expected) =>
    value.length == expected.length && value.keys.toSet().containsAll(expected);

int? _parsePositiveDecimal(dynamic value) {
  if (value == null) return null;
  if (value is! String || !_positiveDecimal.hasMatch(value)) {
    throw const EntitlementSpecContractException('quantity_not_decimal_string');
  }
  final parsed = BigInt.parse(value);
  if (parsed > _maxInt64) {
    throw const EntitlementSpecContractException('invalid_value');
  }
  return int.parse(value);
}

bool _hasValidUnicode(String value) {
  final units = value.codeUnits;
  for (var index = 0; index < units.length; index++) {
    final unit = units[index];
    if (unit >= 0xd800 && unit <= 0xdbff) {
      if (index + 1 >= units.length ||
          units[index + 1] < 0xdc00 ||
          units[index + 1] > 0xdfff) {
        return false;
      }
      index++;
    } else if (unit >= 0xdc00 && unit <= 0xdfff) {
      return false;
    }
  }
  return true;
}

class EntitlementSpecContract {
  const EntitlementSpecContract._({
    required this.entitlementMode,
    required this.trafficQuotaBytes,
    required this.serviceDurationSeconds,
    required this.commercialExpiryPolicy,
    required this.squadTier,
    required this.registeredDeviceLimit,
    required this.concurrentSessionLimit,
    required this.manualNodeSelection,
    required this.consumptionPriorityClass,
  });

  final String entitlementMode;
  final int trafficQuotaBytes;
  final int? serviceDurationSeconds;
  final String commercialExpiryPolicy;
  final String squadTier;
  final int? registeredDeviceLimit;
  final int? concurrentSessionLimit;
  final bool manualNodeSelection;
  final String consumptionPriorityClass;

  factory EntitlementSpecContract.parse(dynamic input) {
    if (input is! Map<String, dynamic> ||
        !_hasExactKeys(input, _specKeys) ||
        input['access_profile'] is! Map<String, dynamic>) {
      throw const EntitlementSpecContractException('unexpected_shape');
    }
    final profile = input['access_profile'] as Map<String, dynamic>;
    if (!_hasExactKeys(profile, _profileKeys)) {
      throw const EntitlementSpecContractException('unexpected_shape');
    }
    final traffic = _parsePositiveDecimal(input['traffic_quota_bytes']);
    final duration = _parsePositiveDecimal(input['service_duration_seconds']);
    final registered = _parsePositiveDecimal(
      profile['registered_device_limit'],
    );
    final concurrent = _parsePositiveDecimal(
      profile['concurrent_session_limit'],
    );
    final tier = profile['squad_tier'];
    final manual = profile['manual_node_selection'];
    if (traffic == null ||
        input['schema_version'] != 1 ||
        tier is! String ||
        tier.isEmpty ||
        tier.trim() != tier ||
        tier.runes.length > 64 ||
        !_hasValidUnicode(tier) ||
        manual is! bool) {
      throw const EntitlementSpecContractException('invalid_value');
    }
    final mode = input['entitlement_mode'];
    final expiry = input['commercial_expiry_policy'];
    final priority = input['consumption_priority_class'];
    if (mode == 'timed_traffic') {
      if (duration == null || expiry != 'duration' || priority != 'timed') {
        throw const EntitlementSpecContractException('invalid_value');
      }
    } else if (mode == 'traffic_only') {
      if (duration != null || expiry != 'none' || priority != 'flex') {
        throw const EntitlementSpecContractException('invalid_value');
      }
    } else {
      throw const EntitlementSpecContractException('invalid_value');
    }
    return EntitlementSpecContract._(
      entitlementMode: mode as String,
      trafficQuotaBytes: traffic,
      serviceDurationSeconds: duration,
      commercialExpiryPolicy: expiry as String,
      squadTier: tier,
      registeredDeviceLimit: registered,
      concurrentSessionLimit: concurrent,
      manualNodeSelection: manual,
      consumptionPriorityClass: priority as String,
    );
  }

  Map<String, dynamic> _canonicalMap() => <String, dynamic>{
    'access_profile': <String, dynamic>{
      'concurrent_session_limit': concurrentSessionLimit?.toString(),
      'manual_node_selection': manualNodeSelection,
      'registered_device_limit': registeredDeviceLimit?.toString(),
      'squad_tier': squadTier,
    },
    'commercial_expiry_policy': commercialExpiryPolicy,
    'consumption_priority_class': consumptionPriorityClass,
    'entitlement_mode': entitlementMode,
    'schema_version': 1,
    'service_duration_seconds': serviceDurationSeconds?.toString(),
    'traffic_quota_bytes': trafficQuotaBytes.toString(),
  };

  String toCanonicalJson() => jsonEncode(_canonicalMap());

  String sha256Hex() => sha256
      .convert(utf8.encode('$_hashDomain${toCanonicalJson()}'))
      .toString();
}

String hashEntitlementSpec(EntitlementSpecContract spec) => spec.sha256Hex();
