import tempfile
import unittest
from pathlib import Path
import xml.etree.ElementTree as ET

try:
    from rel002_android_capture import observe_trace, read_png
except ImportError:
    observe_trace = read_png = None

try:
    from rel002_android_capture import classify_trace
except ImportError:
    classify_trace = None

try:
    from rel002_android_capture import assess_native_trace_bookends
except ImportError:
    assess_native_trace_bookends = None


class Clock:
    def __init__(self):
        self.value = 0.0
    def now(self):
        return self.value
    def wait(self, seconds):
        self.value += seconds


SUCCESS = {'result': 'exit_tls_verified', 'exit_verified': True,
           'TLS_verified': True, 'exit_ip': '168.144.45.134', 'tls': 'TLSv1.3'}
LOADING = {'result': 'loading_or_unavailable', 'exit_verified': False,
           'TLS_verified': False}
FAILURE = {'result': 'failed', 'exit_verified': False, 'TLS_verified': False}
URL = 'https://www.cloudflare.com/cdn-cgi/trace?verstro_c20=0129ed2c-sg-reality'


def trace_ui(ip='168.144.45.134', **fields):
    # Synthetic UI fixture; no address here is an observed device response.
    values = dict(h='www.cloudflare.com', ip=ip, tls='TLSv1.3',
                  ts='1700000001.000', visit_scheme='https', http='http/2', loc='SG')
    values.update(fields)
    root = ET.Element('hierarchy')
    ET.SubElement(root, 'node', package='com.android.chrome',
                  **{'resource-id': 'com.android.chrome:id/url_bar', 'text': URL})
    ET.SubElement(root, 'node', package='com.android.chrome',
                  text='\n'.join(k + '=' + v for k, v in values.items() if v is not None))
    return root


class CaptureTests(unittest.TestCase):
    def setUp(self):
        self.assertTrue(callable(observe_trace) and callable(read_png),
                        'bounded trace and binary PNG APIs are missing')

    def test_png_preserves_binary_and_rejects_wrong_type_or_oversize(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'screen.png'
            raw = b'\x89PNG\r\n\x1a\n' + b'\x00binary\xff'
            path.write_bytes(raw)
            self.assertEqual(read_png(path), raw)
            for raw in (b'<hierarchy/>', b'', b'\x89PNG\r\n\x1a\n' + b'x' * 1048576):
                path.write_bytes(raw)
                with self.assertRaises(ValueError):
                    read_png(path)

    def collect(self, rows, durations=None, check=None):
        clock = Clock()
        reads = []
        def read(seconds):
            reads.append(seconds)
            clock.value += (durations or [0] * len(rows))[len(reads) - 1]
            return dict(rows[len(reads) - 1])
        result = observe_trace(read, checkpoint=check or (lambda: None),
                               clock=clock.now, wait=clock.wait)
        return result, reads, clock

    def test_loading_then_success_runs_twice_in_same_call(self):
        result, reads, clock = self.collect([LOADING, SUCCESS], [1, 2])
        self.assertEqual(result['observation']['result'], 'exit_tls_verified')
        self.assertEqual(result['observations'], 2)
        self.assertEqual(reads, [10, 8])
        self.assertEqual(clock.value, 4)

    def test_first_success_or_failure_never_observed_again(self):
        for row in (SUCCESS, FAILURE,
                    dict(SUCCESS, exit_ip='2400:6180:0:d2:0:2:e4f9:7000')):
            result, reads, _ = self.collect([row])
            self.assertEqual(result['observation'], row)
            self.assertEqual(len(reads), 1)

    def test_two_loading_results_stop_without_third_read_or_navigation(self):
        result, reads, _ = self.collect([LOADING, LOADING])
        self.assertEqual(result['observations'], 2)
        self.assertEqual(len(reads), 2)
        self.assertEqual(result['observation'], LOADING)

    def test_elapsed_window_is_not_reset_or_late_success_accepted(self):
        result, reads, _ = self.collect([SUCCESS], [10])
        self.assertEqual(result['observation']['result'], 'loading_or_unavailable')
        self.assertEqual(result['reason'], 'observation_deadline')
        self.assertEqual(len(reads), 1)
        result, reads, _ = self.collect([LOADING, SUCCESS], [9, 0])
        self.assertEqual(len(reads), 1)
        self.assertEqual(result['reason'], 'observation_deadline')

    def test_scheduler_delay_at_final_result_cannot_report_late_success(self):
        stamps = iter([0, 0, 9.9, 10.1])
        result = observe_trace(lambda _: dict(SUCCESS), checkpoint=lambda: None,
                               clock=lambda: next(stamps), wait=lambda _: None)
        self.assertEqual(result['observation']['result'], 'loading_or_unavailable')
        self.assertEqual(result['reason'], 'observation_deadline')
        self.assertEqual(result['elapsed_seconds'], 10.1)

    def test_original_scope_checkpoint_failure_and_signal_propagate(self):
        calls = []
        def denied():
            calls.append(1)
            if len(calls) == 3:
                raise InterruptedError('original window stopped')
        with self.assertRaises(InterruptedError):
            self.collect([LOADING, SUCCESS], check=denied)
        def read(seconds):
            raise TimeoutError('bounded read failed')
        with self.assertRaises(TimeoutError):
            observe_trace(read, checkpoint=lambda: None,
                          clock=Clock().now, wait=lambda _: None)

    def test_clock_discontinuity_is_rejected(self):
        clock = Clock()
        def read(seconds):
            clock.value = -1
            return SUCCESS
        with self.assertRaises(ValueError):
            observe_trace(read, checkpoint=lambda: None, clock=clock.now,
                          wait=clock.wait)

    def test_unknown_or_inconsistent_success_is_rejected(self):
        for row in ({'result': 'new'}, dict(SUCCESS, TLS_verified=False),
                    dict(SUCCESS, exit_ip='other'), dict(SUCCESS, tls='TLSv1.0')):
            with self.subTest(row=row), self.assertRaises(ValueError):
                self.collect([row])

    def test_unverified_https_settles_once_without_becoming_success(self):
        self.assertTrue(callable(classify_trace), 'trace classification API missing')
        partial = classify_trace(trace_ui('2001:db8::1'), expected_url=URL,
                                 navigation_wall=1700000000, observed_wall=1700000002)
        result, reads, _ = self.collect([partial])
        self.assertEqual(len(reads), 1)
        self.assertEqual(result['observation']['result'], 'https_egress_unverified')
        self.assertFalse(result['observation']['exit_verified'])
        self.assertFalse(result['observation']['TLS_verified'])

    def test_unverified_https_still_obeys_original_deadline_and_shape(self):
        partial = {'result': 'https_egress_unverified', 'exit_verified': False,
                   'TLS_verified': False, 'https_response_observed': True,
                   'ip_version': 6, 'observed_ip_sha256': 'a' * 64, 'tls': 'TLSv1.3'}
        result, _, _ = self.collect([partial], [10])
        self.assertEqual(result['reason'], 'observation_deadline')
        for row in (dict(partial, exit_verified=True), dict(partial, TLS_verified=True),
                    dict(partial, ip_version=0), dict(partial, observed_ip_sha256='bad'),
                    dict(partial, https_response_observed=False), dict(partial, tls='TLSv1.0'),
                    dict(partial, exit_ip='2001:db8::1'), dict(partial, ip='2001:db8::1')):
            with self.subTest(row=row), self.assertRaises(ValueError):
                self.collect([row])


class TraceClassificationTests(unittest.TestCase):
    def setUp(self):
        self.assertTrue(callable(classify_trace), 'trace classification API missing')

    def classify(self, root=None, **kwargs):
        args = dict(expected_url=URL, navigation_wall=1700000000,
                    observed_wall=1700000002)
        args.update(kwargs)
        return classify_trace(root if root is not None else trace_ui(), **args)

    def test_fixed_ipv4_success_and_tls_versions(self):
        for tls in ('TLSv1.2', 'TLSv1.3'):
            result = self.classify(trace_ui(tls=tls))
            self.assertEqual(result['result'], 'exit_tls_verified')
            self.assertEqual(result['exit_ip'], '168.144.45.134')
            self.assertTrue(result['TLS_verified'] and result['exit_verified'])

    def test_only_pinned_same_instance_ipv6_matches_including_expanded_spelling(self):
        for ip in ('2400:6180:0:d2:0:2:e4f9:7000',
                   '2400:6180:0000:00d2:0000:0002:e4f9:7000'):
            result = self.classify(trace_ui(ip))
            self.assertEqual(result['result'], 'exit_tls_verified')
            self.assertEqual(result['exit_ip'], '2400:6180:0:d2:0:2:e4f9:7000')
        for ip in ('2400:6180:0:d2:0:2:e4f9:7001', '::ffff:168.144.45.134'):
            self.assertEqual(self.classify(trace_ui(ip))['result'],
                             'https_egress_unverified')

    def test_other_ipv4_and_ipv6_are_observed_but_unverified_and_redacted(self):
        for ip, version in (('192.0.2.4', 4), ('2001:db8::1', 6)):
            result = self.classify(trace_ui(ip))
            self.assertEqual(result['result'], 'https_egress_unverified')
            self.assertTrue(result['https_response_observed'])
            self.assertFalse(result['exit_verified'] or result['TLS_verified'])
            self.assertEqual(result['ip_version'], version)
            self.assertEqual(len(result['observed_ip_sha256']), 64)
            self.assertNotIn(ip, str(result))
            self.assertNotIn('exit_ip', result)

    def test_browser_error_is_failure_and_foreign_app_text_is_ignored(self):
        root = trace_ui()
        ET.SubElement(root, 'node', package='other.app', text='ERR_FAKE_ERROR')
        self.assertEqual(self.classify(root)['result'], 'exit_tls_verified')
        ET.SubElement(root, 'node', package='com.android.chrome', text='net::ERR_CONNECTION_CLOSED')
        result = self.classify(root)
        self.assertEqual(result['result'], 'failed')
        self.assertEqual(result['errors'], ['ERR_CONNECTION_CLOSED'])
        self.assertFalse(result['exit_verified'] or result['TLS_verified'])

    def test_missing_body_or_field_stays_unknown(self):
        for field in ('h', 'ip', 'tls', 'ts', 'visit_scheme', 'http'):
            self.assertEqual(self.classify(trace_ui(**{field: None}))['result'],
                             'loading_or_unavailable')
        root = trace_ui()
        root.remove(root[1])
        self.assertEqual(self.classify(root)['result'], 'loading_or_unavailable')

    def test_full_nonce_url_and_chrome_identity_required(self):
        for url in (URL.replace('0129ed2c', 'ffffffff'), URL + '#fragment',
                    URL.replace('https:', 'http:'), URL.replace('cloudflare.com', 'example.com'),
                    URL + '&extra=1'):
            root = trace_ui(); root[0].set('text', url)
            with self.subTest(url=url), self.assertRaises(ValueError):
                self.classify(root)
        root = trace_ui(); root[0].set('package', 'other.app')
        with self.assertRaises(ValueError):
            self.classify(root)
        root = trace_ui(); root.append(ET.fromstring(ET.tostring(root[0])))
        with self.assertRaises(ValueError):
            self.classify(root)
        for display in (URL.removeprefix('https://'),
                        URL.removeprefix('https://www.')):
            root = trace_ui(); root[0].set('text', display)
            self.assertEqual(self.classify(root)['result'], 'exit_tls_verified')

    def test_duplicate_or_split_trace_fields_cannot_be_combined(self):
        root = trace_ui(); root[1].set('text', root[1].get('text') + '\nip=168.144.45.134')
        with self.assertRaises(ValueError):
            self.classify(root)
        root = trace_ui(); body = root[1].get('text'); root.remove(root[1])
        for line in body.splitlines():
            ET.SubElement(root, 'node', package='com.android.chrome', text=line)
        self.assertEqual(self.classify(root)['result'], 'loading_or_unavailable')
        root = trace_ui(); root.append(ET.fromstring(ET.tostring(root[1])))
        with self.assertRaises(ValueError):
            self.classify(root)

    def test_wrong_host_scheme_tls_or_stale_response_is_not_a_browser_error(self):
        for fields in ({'h': 'example.com'}, {'visit_scheme': 'http'}, {'tls': 'TLSv1.0'},
                       {'ts': '1699999990'}, {'ts': '1700000010'}, {'http': 'invented'}):
            result = self.classify(trace_ui(**fields))
            self.assertEqual(result['result'], 'loading_or_unavailable')
            self.assertFalse(result['exit_verified'] or result['TLS_verified'])

    def test_bad_addresses_clocks_timestamps_and_target_are_rejected(self):
        for ip in ('invalid', '2001:db8::1%wlan0', '168.144.45.134:443'):
            with self.subTest(ip=ip), self.assertRaises(ValueError):
                self.classify(trace_ui(ip))
        for ts in ('nan', 'inf', '1e999', '-1', '1.2.3'):
            with self.subTest(ts=ts), self.assertRaises(ValueError):
                self.classify(trace_ui(ts=ts))
        for kwargs in ({'navigation_wall': float('nan')}, {'observed_wall': float('inf')},
                       {'navigation_wall': True}, {'observed_wall': 1699999999},
                       {'expected_url': URL.replace('cloudflare.com', 'example.com')}):
            with self.subTest(kwargs=kwargs), self.assertRaises(ValueError):
                self.classify(**kwargs)


class NativeEvidenceTests(unittest.TestCase):
    def setUp(self):
        self.assertTrue(callable(assess_native_trace_bookends),
                        'native fact assessment API missing')

    def assess(self, before=None, after=None, **changes):
        arguments = dict(expected_url=URL, navigation_wall=1700000000,
                         before_wall=1700000002, after_wall=1700000004,
                         elapsed_seconds=3.0, capture_started_wall=1700000000)
        arguments.update(changes)
        return assess_native_trace_bookends(
            before if before is not None else trace_ui(),
            after if after is not None else trace_ui(), **arguments)

    def test_two_complete_pinned_native_observations_are_connection_facts_only(self):
        for ip in ('168.144.45.134', '2400:6180:0:d2:0:2:e4f9:7000'):
            result = self.assess(trace_ui(ip), trace_ui(ip))
            self.assertEqual(result['result'], 'native_exit_tls_evidence')
            self.assertEqual(result['exit_ip'], ip)
            self.assertTrue(result['exit_verified'] and result['TLS_verified'])
            self.assertFalse(result['full_acceptance'])
            self.assertEqual(result['visual_acceptance'], 'not_evaluated')

    def test_chrome_translation_overlay_does_not_erase_complete_native_response(self):
        before, after = trace_ui(), trace_ui()
        for root in (before, after):
            ET.SubElement(root, 'node', package='com.android.chrome', text='翻译网页吗？')
        self.assertEqual(self.assess(before, after)['result'], 'native_exit_tls_evidence')

    def test_missing_stale_unknown_or_error_body_never_verifies(self):
        for root in (trace_ui(ts=None), trace_ui(ts='1699999000'),
                     trace_ui('2001:db8::1')):
            for first, second in ((root, trace_ui()), (trace_ui(), root)):
                result = self.assess(first, second)
                self.assertEqual(result['result'], 'native_unverified')
                self.assertFalse(result['exit_verified'] or result['TLS_verified'])
                self.assertFalse(result['full_acceptance'])
        root = trace_ui()
        ET.SubElement(root, 'node', package='com.android.chrome', text='ERR_CONNECTION_CLOSED')
        self.assertEqual(self.assess(root, root)['result'], 'native_unverified')

    def test_mismatching_known_exit_or_tls_is_not_one_consistent_fact(self):
        for after in (trace_ui('2400:6180:0:d2:0:2:e4f9:7000'), trace_ui(tls='TLSv1.2')):
            result = self.assess(trace_ui(), after)
            self.assertEqual(result['result'], 'native_unverified')
            self.assertFalse(result['exit_verified'] or result['TLS_verified'])

    def test_clock_reversal_expired_interval_and_large_wall_raw_disagreement_reject(self):
        for changes in ({'elapsed_seconds': 10}, {'elapsed_seconds': -1},
                        {'elapsed_seconds': float('nan')}, {'elapsed_seconds': True},
                        {'after_wall': 1700000001}, {'before_wall': 1699999999},
                        {'after_wall': 1700000020}, {'before_wall': float('inf')},
                        {'capture_started_wall': True}, {'capture_started_wall': 1700000001}):
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                self.assess(**changes)

    def test_capture_deadline_uses_original_start_and_cannot_restart_at_navigation(self):
        for after in (1700000540, 1700000542):
            with self.subTest(after=after), self.assertRaises(ValueError):
                self.assess(trace_ui(ts='1700000539'), trace_ui(ts='1700000539'),
                            navigation_wall=1700000538, before_wall=1700000539,
                            after_wall=after, elapsed_seconds=3)

    def test_each_snapshot_must_have_exact_nonce_and_unambiguous_body(self):
        for broken in ('url', 'duplicate'):
            root = trace_ui()
            if broken == 'url':
                root[0].set('text', URL.replace('0129ed2c', 'ffffffff'))
            else:
                root[1].set('text', root[1].get('text') + '\nip=168.144.45.134')
            with self.subTest(broken=broken), self.assertRaises(ValueError):
                self.assess(trace_ui(), root)

    def test_native_fact_cannot_be_used_as_old_visual_pass_result(self):
        result = self.assess()
        self.assertNotEqual(result['result'], 'exit_tls_verified')
        with self.assertRaises(ValueError):
            observe_trace(lambda _: result, checkpoint=lambda: None,
                          clock=lambda: 0, wait=lambda _: None)


if __name__ == '__main__':
    unittest.main()
