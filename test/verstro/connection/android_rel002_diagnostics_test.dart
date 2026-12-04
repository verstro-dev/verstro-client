import 'dart:convert';

import 'package:fl_clash/verstro/connection/android_rel002_diagnostics.dart';
import 'package:fl_clash/verstro/verstro_flags.dart';
import 'package:flutter_test/flutter_test.dart';

const _route =
    '[TCP] 192.0.2.4:1234 --> www.cloudflare.com:443 '
    'using GLOBAL[us-buyvm-1-reality]';
const _failure =
    '[TCP] dial GLOBAL 192.0.2.4:1234 --> www.cloudflare.com:443 '
    'error: REALITY handshake: i/o timeout secret-canary';

List<Map<String, dynamic>> _dataRows(List<String> output) => output
    .map(
      (line) =>
          jsonDecode(line.substring('VERSTRO_REL002_DIAG '.length))
              as Map<String, dynamic>,
    )
    .where((row) => row['phase'] != 'capture')
    .toList();

void main() {
  testWidgets('first I/O markers stay bounded enums without claiming TLS', (
    tester,
  ) async {
    final output = <String>[];
    final capture = AndroidRel002Diagnostics(
      startLog: (_) {},
      stopLog: () {},
      emit: output.add,
    )..start();
    capture.onReady();
    for (final phase in ['first_write', 'first_read']) {
      capture.onLog('[VERSTRO_REL002_STAGE v1] sgp-1-reality $phase entered');
      capture.onLog('[VERSTRO_REL002_STAGE v1] sgp-1-reality $phase returned');
      capture.onLog('[VERSTRO_REL002_STAGE v1] sgp-1-reality $phase eof');
      capture.onLog(
        '[VERSTRO_REL002_STAGE v1] sgp-1-reality $phase tls_success',
      );
    }
    expect(_dataRows(output).map((row) => [row['phase'], row['result']]), [
      ['first_write', 'entered'],
      ['first_write', 'returned'],
      ['first_write', 'eof'],
      ['first_read', 'entered'],
      ['first_read', 'returned'],
      ['first_read', 'eof'],
    ]);
    expect(output.join(), isNot(contains('tls_success')));
    capture.close();
  });

  testWidgets('private VLESS stage marker preserves leaf and exact call stage', (
    tester,
  ) async {
    final output = <String>[];
    final capture = AndroidRel002Diagnostics(
      startLog: (_) {},
      stopLog: () {},
      emit: output.add,
    )..start();
    capture.onReady();
    capture.onLog(
      '[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality tcp_connect timeout',
    );
    capture.onLog(
      '[VERSTRO_REL002_STAGE v1] sgp-1-reality stream_setup returned',
    );
    expect(_dataRows(output), [
      {
        'target': 'www.cloudflare.com',
        'transport': 'tcp',
        'route': 'us-buyvm-1-reality',
        'phase': 'tcp_connect',
        'result': 'timeout',
      },
      {
        'target': 'www.cloudflare.com',
        'transport': 'tcp',
        'route': 'sgp-1-reality',
        'phase': 'stream_setup',
        'result': 'returned',
      },
    ]);
    for (final marker in [
      '[VERSTRO_REL002_STAGE v1] private-canary tcp_connect timeout',
      '[VERSTRO_REL002_STAGE v1] sgp-1-reality tcp_connect entered',
      '[VERSTRO_REL002_STAGE v1] sgp-1-reality stream_setup entered',
      '[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality tls_success returned',
      '[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality stream_setup tls_success',
      '[VERSTRO_REL002_STAGE v1] us-buyvm-1-ss tcp_connect timeout',
      '[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality tcp_connect timeout private-canary',
    ]) {
      capture.onLog(marker);
    }
    expect(_dataRows(output), hasLength(2));
    expect(output.join(), isNot(contains('private-canary')));
    capture.close();
  });

  testWidgets(
    'capture status proves each local stage without revealing other targets',
    (tester) async {
      final output = <String>[];
      final capture = AndroidRel002Diagnostics(
        startLog: (_) {},
        stopLog: () {},
        emit: output.add,
      )..start();
      capture.onReady();
      capture.onReady();
      capture.onLog(
        '[TCP] private-source --> private-target:443 private-canary',
      );
      capture.onLog('[UDP] another-private-canary');
      final rows = output
          .map((s) => jsonDecode(s.substring('VERSTRO_REL002_DIAG '.length)))
          .toList();
      expect(rows, [
        {
          'target': null,
          'transport': 'unknown',
          'route': 'unknown',
          'phase': 'capture',
          'result': 'started',
        },
        {
          'target': null,
          'transport': 'unknown',
          'route': 'unknown',
          'phase': 'capture',
          'result': 'subscription_requested',
        },
        {
          'target': null,
          'transport': 'unknown',
          'route': 'unknown',
          'phase': 'capture',
          'result': 'core_event_seen',
        },
      ]);
      expect(output.join(), isNot(contains('private')));
      capture.close();
    },
  );

  testWidgets(
    'delayed core ready starts once without extending original deadline',
    (tester) async {
      var starts = 0;
      var elapsed = Duration.zero;
      Duration? requestedWindow;
      var stops = 0;
      final output = <String>[];
      final capture = AndroidRel002Diagnostics(
        startLog: (remaining) {
          starts++;
          requestedWindow = remaining;
        },
        stopLog: () => stops++,
        emit: output.add,
        elapsed: () => elapsed,
      )..start();
      expect(starts, 0);
      capture.onLog(_route);
      expect(_dataRows(output), isEmpty);
      expect(output.length, 1); // Capture started; no subscription yet.
      await tester.pump(const Duration(seconds: 12));
      elapsed = const Duration(seconds: 12);
      capture.onReady();
      capture.onReady();
      expect(starts, 1);
      expect(requestedWindow, const Duration(minutes: 9, seconds: 48));
      capture.onLog(_route);
      expect(_dataRows(output).length, 1);
      expect(output.length, 4);
      await tester.pump(const Duration(minutes: 9, seconds: 48));
      capture.onLog(_route);
      expect(_dataRows(output).length, 1);
      expect(output.length, 4); // Nothing emitted after original deadline.
      expect(stops, 1);
    },
  );

  testWidgets('late ready after close or original deadline never subscribes', (
    tester,
  ) async {
    for (final disposeEarly in [true, false]) {
      var starts = 0;
      var stops = 0;
      final capture = AndroidRel002Diagnostics(
        startLog: (_) => starts++,
        stopLog: () => stops++,
        emit: (_) {},
      )..start();
      if (disposeEarly) {
        capture.close();
      } else {
        await tester.pump(const Duration(minutes: 10));
      }
      capture.onReady();
      capture.start();
      expect(starts, 0);
      expect(stops, 0);
    }
  });

  test('requires opt in AND Android AND exact isolated package', () {
    for (final platform in [false, true]) {
      for (final package in [
        'com.verstro.app',
        'com.verstro.app.dev',
        'other',
      ]) {
        for (final flag in [false, true]) {
          expect(
            androidRel002DiagnosticsAllowed(
              isAndroid: platform,
              packageName: package,
              optIn: flag,
            ),
            platform && package == 'com.verstro.app.dev' && flag,
          );
        }
      }
    }
    expect(
      androidRel002DiagnosticsAllowed(
        isAndroid: true,
        packageName: 'com.verstro.app.dev',
      ),
      kAndroidRel002Diagnostics,
    );
  });

  testWidgets(
    'captures only fixed schema; route observation is not TLS success',
    (tester) async {
      final output = <String>[];
      var starts = 0;
      var stops = 0;
      final capture =
          AndroidRel002Diagnostics(
              startLog: (_) => starts++,
              stopLog: () => stops++,
              emit: output.add,
            )
            ..start()
            ..onReady();
      capture.start();
      capture.onLog(_route);
      capture.onLog(_failure);
      expect(starts, 1);
      expect(_dataRows(output), [
        {
          'target': 'www.cloudflare.com',
          'transport': 'tcp',
          'route': 'us-buyvm-1-reality',
          'phase': 'route',
          'result': 'route_observed',
        },
        {
          'target': 'www.cloudflare.com',
          'transport': 'tcp',
          'route': 'unknown',
          'phase': 'dial',
          'result': 'timeout',
        },
      ]);
      expect(output.join(), isNot(contains('secret-canary')));
      expect(output.join(), isNot(contains('192.0.2.4')));
      capture.close();
      capture.close();
      expect(stops, 1);
    },
  );

  testWidgets(
    'rejects other traffic, domain lookalikes, embedded domain and oversized input',
    (tester) async {
      final output = <String>[];
      final capture =
          AndroidRel002Diagnostics(
              startLog: (_) {},
              stopLog: () {},
              emit: output.add,
            )
            ..start()
            ..onReady();
      for (final input in [
        '[TCP] src --> api.myip.com:443 using DIRECT',
        _route.replaceAll('www.cloudflare.com', 'evil.www.cloudflare.com'),
        _route.replaceAll('www.cloudflare.com', 'www.cloudflare.com.evil'),
        '[TCP] src --> evil.test:443 error: www.cloudflare.com:443 secret-canary',
        '[TCP] src --> evil.test:443 error: --> www.cloudflare.com:443 using DIRECT',
        'https://www.cloudflare.com/private?token=secret-canary',
        '$_route\nprivate secret-canary',
        '$_route${'x' * 8192}',
        '[UDP] DNS query www.cloudflare.com token=secret-canary',
      ]) {
        capture.onLog(input);
      }
      expect(_dataRows(output), isEmpty);
      expect(output.length, 3);
      expect(output.join(), isNot(contains('secret-canary')));
      capture.close();
    },
  );

  testWidgets('known route whitelist does not copy arbitrary chain or errors', (
    tester,
  ) async {
    final output = <String>[];
    final capture =
        AndroidRel002Diagnostics(
            startLog: (_) {},
            stopLog: () {},
            emit: output.add,
          )
          ..start()
          ..onReady();
    for (final route in [
      'us-buyvm-1-ss',
      'sgp-1-reality',
      'sgp-1-ss',
      'DIRECT',
      'REJECT',
      'private-secret',
    ]) {
      capture.onLog(
        '[UDP] src --> www.cloudflare.com:443 using GLOBAL[$route]',
      );
    }
    expect(_dataRows(output).map((row) => row['route']), [
      'us-buyvm-1-ss',
      'sgp-1-reality',
      'sgp-1-ss',
      'direct',
      'reject',
      'unknown',
    ]);
    expect(output.join(), isNot(contains('private-secret')));
    capture.close();
  });

  testWidgets(
    'only known TUN control failures can be retained without a target',
    (tester) async {
      final output = <String>[];
      final capture =
          AndroidRel002Diagnostics(
              startLog: (_) {},
              stopLog: () {},
              emit: output.add,
            )
            ..start()
            ..onReady();
      capture.onLog('[TUN] default interface lost by monitor');
      capture.onLog(
        '[TUN] get tun name failed for fd 42, fallback to use tun interface name private-canary',
      );
      capture.onLog(
        '[TUN] Auto detect interface for private-canary failed, return invalid',
      );
      capture.onLog('[TUN] unrelated private-canary');
      expect(_dataRows(output).length, 2);
      expect(output.join(), isNot(contains('private-canary')));
      expect(output.join(), isNot(contains('42')));
      capture.close();
    },
  );

  testWidgets(
    '16 record cap stops subscription once and never restarts or emits raw payload',
    (tester) async {
      final output = <String>[];
      var starts = 0;
      var stops = 0;
      final capture =
          AndroidRel002Diagnostics(
              startLog: (_) => starts++,
              stopLog: () => stops++,
              emit: output.add,
            )
            ..start()
            ..onReady();
      for (var i = 0; i < 20; i++) {
        capture.onLog(_route);
      }
      capture.start();
      capture.close();
      expect(output.length, 16);
      expect(_dataRows(output).length, 13);
      expect(starts, 1);
      expect(stops, 1);
    },
  );

  testWidgets('deadline timer closes even without logs', (tester) async {
    var stops = 0;
    final output = <String>[];
    final capture =
        AndroidRel002Diagnostics(
            startLog: (_) {},
            stopLog: () => stops++,
            emit: output.add,
          )
          ..start()
          ..onReady();
    await tester.pump(const Duration(minutes: 10));
    capture.onLog(_route);
    capture.start();
    expect(_dataRows(output), isEmpty);
    expect(output.length, 2);
    expect(stops, 1);
    capture.close();
  });

  testWidgets(
    'elapsed expiry or invalid clock is sticky even before timer runs',
    (tester) async {
      for (final badTime in [
        const Duration(minutes: 10),
        const Duration(seconds: -1),
      ]) {
        var now = Duration.zero;
        var stops = 0;
        final output = <String>[];
        final capture =
            AndroidRel002Diagnostics(
                startLog: (_) {},
                stopLog: () => stops++,
                emit: output.add,
                elapsed: () => now,
              )
              ..start()
              ..onReady();
        now = badTime;
        capture.onLog(_route);
        now = Duration.zero;
        capture.onLog(_route);
        expect(_dataRows(output), isEmpty);
        expect(output.length, 2);
        expect(stops, 1);
        capture.close();
      }
    },
  );

  testWidgets('close before start and logs before start cannot capture later', (
    tester,
  ) async {
    var starts = 0;
    final output = <String>[];
    final capture = AndroidRel002Diagnostics(
      startLog: (_) => starts++,
      stopLog: () {},
      emit: output.add,
    );
    capture.onLog(_route);
    capture.close();
    capture.start();
    capture.onLog(_route);
    expect(starts, 0);
    expect(output, isEmpty);
  });
}
