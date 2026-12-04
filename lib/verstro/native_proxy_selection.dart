import 'dart:convert';

import 'package:crypto/crypto.dart';

/// A same-read native state witness, not proof of a request's actual egress.
/// Kept in the automation identifier; it adds no spoken or visible UI text.
String? nativeProxySelectionIdentifier({
  required String groupName,
  required String proxyName,
  required Map<String, dynamic>? snapshot,
}) {
  final serial = snapshot?['serial'];
  if (snapshot == null ||
      snapshot['schema'] != 'verstro.native-selection/v1' ||
      snapshot['ready'] != true ||
      snapshot['mode'] != 'global' ||
      snapshot['concreteLeaf'] != true ||
      serial is! int ||
      serial <= 0 ||
      serial > 9007199254740991 ||
      groupName.isEmpty ||
      proxyName.isEmpty ||
      snapshot['primary'] != groupName ||
      snapshot['global'] != groupName ||
      snapshot['selected'] != proxyName) {
    return null;
  }
  final group = sha256.convert(utf8.encode(groupName));
  final leaf = sha256.convert(utf8.encode(proxyName));
  if (snapshot.containsKey('endpoint') && !snapshot.containsKey('listener')) {
    return null;
  }
  if (snapshot.containsKey('listener')) {
    final raw = snapshot['listener'];
    if (raw is! Map) return null;
    final audit = raw['schema'] == 'verstro.listener-proof/v2';
    if (!(audit
        ? raw.length == 14
        : raw['schema'] == 'verstro.listener-proof/v1' && raw.length == 11)) {
      return null;
    }
    final instance = raw['instance'],
        generation = raw['generation'],
        uid = raw['uid'],
        port = raw['port'],
        phase = raw['phase'],
        request = raw['requestHash'],
        hop = raw['hopHash'],
        entries = raw['entries'],
        dials = raw['dials'],
        leafID = snapshot['leafIdHash'];
    bool hex(Object? value, int n) =>
        value is String && RegExp('^[0-9a-f]{$n}\$').hasMatch(value);
    bool hashOrEmpty(Object? v) => v == '' || hex(v, 64);
    if (raw['open'] != true ||
        !hex(instance, 32) ||
        !hex(leafID, 64) ||
        generation is! int ||
        generation < 0 ||
        generation > 9007199254740991 ||
        uid is! int ||
        uid < 0 ||
        port is! int ||
        port < 1 ||
        port > 65535 ||
        !const {
          'unclaimed',
          'accepted',
          'entered',
          'hopped',
          'complete',
          'unknown',
          'ambiguous',
          'stale',
          'expired',
          'closed',
        }.contains(phase) ||
        !hashOrEmpty(request) ||
        !hashOrEmpty(hop) ||
        entries is! int ||
        entries < 0 ||
        entries > 1 ||
        dials is! int ||
        dials < 0 ||
        dials > 1) {
      return null;
    }
    if (snapshot.containsKey('endpoint') && !audit) return null;
    if (audit) {
      final finished = raw['finished'],
          stage = raw['failureStage'],
          kind = raw['failureKind'];
      if (finished is! bool ||
          !const {
            'none',
            'dial',
            'stream_setup',
            'context',
            'hop',
            'handler',
          }.contains(stage) ||
          !const {
            'none',
            'dns',
            'timeout',
            'refused',
            'unreachable',
            'reset',
            'eof',
            'tls',
            'cancelled',
            'other',
          }.contains(kind) ||
          ((stage == 'none') != (kind == 'none')) ||
          (finished &&
              const {
                'unclaimed',
                'accepted',
                'entered',
                'hopped',
              }.contains(phase)) ||
          (const {
                'unclaimed',
                'accepted',
                'entered',
                'hopped',
                'complete',
              }.contains(phase) &&
              stage != 'none') ||
          (phase == 'complete' && !finished)) {
        return null;
      }
      final prefix =
          '$serial:$group:$leaf:$leafID:$instance:$generation:$uid:$port:$phase:${request == '' ? '0' : request}:${hop == '' ? '0' : hop}:$entries:$dials:${finished ? 1 : 0}:$stage:$kind';
      if (snapshot.containsKey('endpoint')) {
        final endpoint = snapshot['endpoint'];
        if (endpoint is! Map ||
            endpoint.length != 7 ||
            endpoint['schema'] != 'verstro.selected-endpoint/v1' ||
            !const {
              'original_us',
              'original_sg',
            }.contains(endpoint['addressClass']) ||
            endpoint['port'] is! int ||
            endpoint['port'] < 1 ||
            endpoint['port'] > 65535 ||
            !const {
              'tcp',
              'ws',
              'http',
              'h2',
              'grpc',
              'xhttp',
            }.contains(endpoint['network']) ||
            endpoint['tls'] is! bool ||
            endpoint['reality'] is! bool ||
            endpoint['dialerProxyConfigured'] is! bool) {
          return null;
        }
        return 'verstro.native-selection.v4:$prefix:${endpoint['addressClass']}:${endpoint['port']}:${endpoint['network']}:${endpoint['tls'] ? 1 : 0}:${endpoint['reality'] ? 1 : 0}:${endpoint['dialerProxyConfigured'] ? 1 : 0}';
      }
      return 'verstro.native-selection.v3:$prefix';
    }
    return 'verstro.native-selection.v2:$serial:$group:$leaf:$leafID:$instance:$generation:$uid:$port:$phase:${request == '' ? '0' : request}:${hop == '' ? '0' : hop}:$entries:$dials';
  }
  if (snapshot.containsKey('leafIdHash')) return null;
  return 'verstro.native-selection.v1:$serial:$group:$leaf';
}
