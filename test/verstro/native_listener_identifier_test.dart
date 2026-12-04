import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/native_proxy_selection.dart';

void main() {
  final h = 'a' * 64, instance = 'b' * 32;
  Map<String, dynamic> selection() => {
    'schema': 'verstro.native-selection/v1',
    'serial': 10,
    'ready': true,
    'mode': 'global',
    'global': 'route',
    'primary': 'route',
    'selected': 'sg',
    'concreteLeaf': true,
    'leafIdHash': h,
    'listener': {
      'schema': 'verstro.listener-proof/v1',
      'instance': instance,
      'generation': 3,
      'uid': 10404,
      'port': 7890,
      'open': true,
      'phase': 'unclaimed',
      'requestHash': '',
      'hopHash': '',
      'entries': 0,
      'dials': 0,
    },
  };
  String? id(Map<String, dynamic> s) => nativeProxySelectionIdentifier(
    groupName: 'route',
    proxyName: 'sg',
    snapshot: s,
  );
  test(
    'private witness exports fixed v2 identity with actual listener and leaf ID',
    () {
      final value = id(selection());
      expect(value, startsWith('verstro.native-selection.v2:10:'));
      expect(value, contains(':$h:$instance:3:10404:7890:unclaimed:0:0:0:0'));
    },
  );
  test('ordinary v1 remains compatible without a listener witness', () {
    final s = selection()
      ..remove('listener')
      ..remove('leafIdHash');
    expect(id(s), startsWith('verstro.native-selection.v1:10:'));
  });
  test(
    'malformed closed stale ambiguous and non-scalar private fields never claim ownership',
    () {
      for (final patch in <Map<String, dynamic>>[
        {'open': false},
        {'uid': -1},
        {'port': 0},
        {'generation': -1},
        {'phase': 'invented'},
        {'instance': 'wrong'},
        {'entries': 2},
        {'requestHash': 'private-url'},
      ]) {
        final s = selection();
        s['listener'] = {...s['listener'] as Map<String, dynamic>, ...patch};
        expect(id(s), isNull, reason: '$patch');
      }
      final s = selection()..['leafIdHash'] = 'unknown';
      expect(id(s), isNull);
    },
  );
  test('completed receipt includes only hashes and bounded counts', () {
    final s = selection();
    s['listener'] = {
      ...s['listener'] as Map<String, dynamic>,
      'phase': 'complete',
      'requestHash': 'c' * 64,
      'hopHash': 'd' * 64,
      'entries': 1,
      'dials': 1,
    };
    expect(id(s), contains(':complete:${'c' * 64}:${'d' * 64}:1:1'));
  });
  test(
    'v3 preserves fixed failed-handler audit after expiry without leaf claim',
    () {
      final s = selection();
      s['listener'] = {
        ...s['listener'] as Map<String, dynamic>,
        'schema': 'verstro.listener-proof/v2',
        'phase': 'expired',
        'requestHash': 'c' * 64,
        'entries': 1,
        'dials': 1,
        'finished': true,
        'failureStage': 'dial',
        'failureKind': 'timeout',
      };
      final value = id(s);
      expect(value, startsWith('verstro.native-selection.v3:10:'));
      expect(value, endsWith(':1:1:1:dial:timeout'));
      expect(value!.split(':'), hasLength(17));
      for (final patch in <Map<String, dynamic>>[
        {'finished': 1},
        {'failureKind': 'fixture-private'},
        {'failureStage': 'fixture-private'},
        {'phase': 'complete'},
        {'failureStage': 'none'},
        {
          'phase': 'entered',
          'finished': true,
          'failureStage': 'none',
          'failureKind': 'none',
        },
        {'phase': 'entered', 'finished': false},
      ]) {
        final bad = {
          ...s,
          'listener': {...s['listener'] as Map<String, dynamic>, ...patch},
        };
        expect(id(bad), isNull, reason: '$patch');
      }
    },
  );
  test(
    'v4 same-read public endpoint adds only fixed metadata to audited v3',
    () {
      final s = selection();
      s['listener'] = {
        ...s['listener'] as Map<String, dynamic>,
        'schema': 'verstro.listener-proof/v2',
        'finished': false,
        'failureStage': 'none',
        'failureKind': 'none',
      };
      final endpoint = <String, dynamic>{
        'schema': 'verstro.selected-endpoint/v1',
        'addressClass': 'original_us',
        'port': 8443,
        'network': 'tcp',
        'tls': true,
        'reality': true,
        'dialerProxyConfigured': false,
      };
      s['endpoint'] = endpoint;
      final value = id(s);
      expect(value, startsWith('verstro.native-selection.v4:10:'));
      expect(value, endsWith(':original_us:8443:tcp:1:1:0'));
      expect(value!.split(':'), hasLength(23));
      for (final patch in <Map<String, dynamic>>[
        {'schema': 'wrong'},
        {'addressClass': 'secret.invalid'},
        {'port': 0},
        {'port': 65536},
        {'port': '8443'},
        {'network': 'tcp:private'},
        {'tls': 1},
        {'reality': null},
        {'dialerProxyConfigured': 0},
        {'extra': 'private'},
      ]) {
        expect(
          id({
            ...s,
            'endpoint': {...endpoint, ...patch},
          }),
          isNull,
          reason: '$patch',
        );
      }
      expect(id({...s, 'endpoint': null}), isNull);
      final old = selection()..['endpoint'] = endpoint;
      expect(id(old), isNull);
      final noListener = {...s}
        ..remove('listener')
        ..remove('leafIdHash');
      expect(id(noListener), isNull);
    },
  );
}
