import json
import os
import subprocess
import sys
import time
import unittest
import threading
from types import SimpleNamespace
from unittest import mock

from rel002_owned_evidence import OwnedSockets, classify_event, parse_sockets
import rel002_owned_evidence as evidence_module


class Tests(unittest.TestCase):
    def test_owned_tcp_states_without_addresses_or_pid(self):
        raw = b'p123\nf4\nn127.0.0.1:111->168.144.45.134:8443\nTST=SYN_SENT\nf5\nn127.0.0.1:222->168.144.45.134:8443\nTST=ESTABLISHED\nf6\nn127.0.0.1:333->192.0.2.1:443\nTST=ESTABLISHED\n'
        result = parse_sockets(raw, 123, '168.144.45.134:8443')
        self.assertEqual(result, {'target_states': ['ESTABLISHED', 'SYN_SENT']})
        for private in ('168.144', '192.0.2', '127.0.0', '123'):
            self.assertNotIn(private, json.dumps(result))

    def test_unknown_or_other_process_output_rejected(self):
        cases = [b'p999\nf4\nnx->168.144.45.134:8443\nTST=ESTABLISHED\n',
                 b'p123\nf4\nnx->168.144.45.134:8443\nTST=UNKNOWN\n',
                 b'p123\nf4\nnx->168.144.45.134:8443\n', b'x' * 65537]
        for raw in cases:
            with self.assertRaisesRegex(ValueError, '^owned_socket_schema$'):
                parse_sockets(raw, 123, '168.144.45.134:8443')

    def test_no_record_does_not_claim_not_connected(self):
        self.assertEqual(parse_sockets(b'', 123, '168.144.45.134:8443'), {'target_states': []})

    def test_only_exact_owned_route_and_fixed_destination_logs(self):
        payload = '[TCP] dial ONLY_APPROVED_SG (match Match/) 127.0.0.1:111 --> dl.verstro.com:443 error: private-marker: dial tcp: i/o timeout'
        row = {'method': 'message', 'data': {'type': 'log', 'data': {'LogLevel': 2, 'Payload': payload}}}
        self.assertEqual(classify_event(row), 'dial_reported_timeout')
        for old, new in [('ONLY_APPROVED_SG', 'OTHER'), ('dl.verstro.com:443', 'other.invalid:443')]:
            wrong = json.loads(json.dumps(row).replace(old, new))
            self.assertIsNone(classify_event(wrong))
        row['data']['data']['Payload'] = '[TCP] 127.0.0.1:111 --> dl.verstro.com:443 match Match using ONLY_APPROVED_SG'
        self.assertEqual(classify_event(row), 'route_returned')

    def test_native_stage_events_are_exact_allowlisted_and_never_raw(self):
        def row(payload):
            return {'method': 'message', 'data': {'type': 'log', 'data': {'Payload': payload}}}
        for stage in ('tcp_connect', 'stream_setup'):
            for code in ('entered', 'returned', 'canceled', 'timeout', 'reality_auth_rejected', 'eof', 'unexpected_eof', 'closed', 'permission', 'refused', 'reset', 'unreachable', 'broken_pipe', 'certificate_authority', 'certificate_hostname', 'certificate_invalid', 'dns', 'unknown'):
                payload = '[VERSTRO_TRANSPORT_STAGE v1] ' + stage + ' ' + code
                self.assertEqual(classify_event(row(payload)), 'native_' + stage + '_' + code)
                for extra in (' private-canary', '\n', '\x00'):
                    self.assertIsNone(classify_event(row(payload + extra)))
        for payload in ('[VERSTRO_TRANSPORT_STAGE v2] tcp_connect returned', '[VERSTRO_TRANSPORT_STAGE v1] tls_success returned', '[VERSTRO_TRANSPORT_STAGE v1] stream_setup private-canary'):
            self.assertIsNone(classify_event(row(payload)))

    def test_invalid_event_shapes_and_oversize_logs_rejected(self):
        for row in ({}, {'method': 'other'}, {'method': 'message', 'data': {'type': 'log', 'data': {'Payload': 1}}}):
            self.assertIsNone(classify_event(row))
        row = {'method': 'message', 'data': {'type': 'log', 'data': {'Payload': 'X' * 8193}}}
        with self.assertRaisesRegex(ValueError, '^owned_event_bound$'):
            classify_event(row)

    def test_not_our_process_group_never_runs_lsof(self):
        child = SimpleNamespace(pid=123, poll=lambda: None)
        with mock.patch('rel002_owned_evidence.os.getpgid', return_value=124), mock.patch('rel002_owned_evidence.subprocess.run') as launch:
            with self.assertRaisesRegex(ValueError, '^owned_process_required$'):
                OwnedSockets(child)
            launch.assert_not_called()

    def test_read_failure_does_not_preserve_raw_message(self):
        child = evidence_module.OwnedProcess([sys.executable, '-I', '-B', '-c', 'import sys;sys.stdin.buffer.read(1)'], stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        evidence = None
        try:
            with mock.patch('rel002_owned_evidence._bounded_lsof', side_effect=ValueError('owned_socket_read')):
                evidence = OwnedSockets(child)
                self.assertTrue(evidence.failed.wait(2))
        finally:
            if evidence: evidence.close()
            child.stdin.close(); child.wait(timeout=2)
        self.assertEqual(evidence.snapshot()['error'], 'owned_socket_read')
        self.assertNotIn('private-marker', json.dumps(evidence.snapshot()))

    def test_real_tool_output_has_hard_read_bounds_and_is_reaped(self):
        self.assertTrue(callable(getattr(evidence_module, '_bounded_lsof', None)))
        real_launch, real_read = subprocess.Popen, os.read
        launched, totals, caps = [], {}, {}
        def launch(argv, **kwargs):
            code = 'import os;os.write('+str(output_fd)+',b"X"*1048576)'
            child = real_launch([sys.executable, '-I', '-B', '-c', code], **kwargs)
            launched.append(child)
            totals[child.stdout.fileno()] = 0; totals[child.stderr.fileno()] = 0
            caps[child.stdout.fileno()] = 65537; caps[child.stderr.fileno()] = 4097
            return child
        def read(fd, n):
            data = real_read(fd, n)
            if fd in totals: totals[fd] += len(data)
            return data
        for output_fd in (1, 2):
            totals.clear(); caps.clear()
            with mock.patch('rel002_owned_evidence.subprocess.Popen', side_effect=launch), mock.patch('rel002_owned_evidence.os.read', side_effect=read):
                with self.assertRaisesRegex(ValueError, '^owned_socket_read$'):
                    evidence_module._bounded_lsof(123)
            self.assertIsNotNone(launched[-1].poll())
            for fd, count in totals.items(): self.assertLessEqual(count, caps[fd])
        self.assertEqual(len(launched), 2)

    def test_reaping_cannot_cross_a_socket_query_ownership_fence(self):
        self.assertTrue(hasattr(evidence_module, 'OwnedProcess'))
        child = evidence_module.OwnedProcess([sys.executable, '-I', '-B', '-c', 'import sys;sys.stdin.buffer.read(1)'], stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        entered, release, reaped = threading.Event(), threading.Event(), threading.Event()
        def query(pid):
            entered.set(); release.wait(2)
            self.assertFalse(reaped.is_set())
            return SimpleNamespace(returncode=1, stdout=b'', stderr=b'')
        watcher = evidence = None
        try:
            with mock.patch('rel002_owned_evidence._bounded_lsof', side_effect=query):
                evidence = OwnedSockets(child)
                self.assertTrue(entered.wait(1))
                child.stdin.close()
                watcher = threading.Thread(target=lambda: (child.wait(timeout=2), reaped.set()))
                watcher.start()
                self.assertFalse(reaped.wait(.05))
                release.set(); evidence.close(); watcher.join(3)
                self.assertTrue(reaped.is_set())
        finally:
            release.set()
            if evidence: evidence.close()
            if child.poll() is None: child.kill(); child.wait(timeout=2)
            if watcher: watcher.join(3)

    def test_selector_setup_or_close_failure_still_reaps_real_tool(self):
        real_launch = subprocess.Popen
        real_selector = evidence_module.selectors.DefaultSelector
        for phase in ('setup', 'close'):
            with self.subTest(phase=phase):
                launched = []
                def launch(argv, **kwargs):
                    code = 'import os,time;os.write(1,b"X"*65537);time.sleep(30)'
                    child = real_launch([sys.executable, '-I', '-B', '-c', code], **kwargs)
                    launched.append(child)
                    return child
                class Selector:
                    def __init__(self):
                        if phase == 'setup': raise RuntimeError('synthetic_selector_setup')
                        self.inner = real_selector()
                    def register(self, *a): return self.inner.register(*a)
                    def unregister(self, *a): return self.inner.unregister(*a)
                    def get_map(self): return self.inner.get_map()
                    def select(self, *a): return self.inner.select(*a)
                    def close(self):
                        self.inner.close()
                        raise RuntimeError('synthetic_selector_close')
                try:
                    with mock.patch('rel002_owned_evidence.subprocess.Popen', side_effect=launch), mock.patch('rel002_owned_evidence.selectors.DefaultSelector', Selector):
                        try: evidence_module._bounded_lsof(123)
                        except BaseException: pass
                    self.assertEqual(len(launched), 1)
                    self.assertIsNotNone(launched[0].poll())
                finally:
                    for child in launched:
                        if child.poll() is None: child.kill(); child.wait(timeout=2)
                        if child.stdout: child.stdout.close()
                        if child.stderr: child.stderr.close()

    @unittest.skipUnless(sys.platform == 'darwin', 'Darwin lsof metadata format')
    def test_real_owned_loopback_tcp_and_sampler_cleanup(self):
        code = 'import socket,sys;s=socket.socket();s.bind(("127.0.0.1",0));s.listen(1);c=socket.create_connection(s.getsockname());a,_=s.accept();print(s.getsockname()[1],flush=True);sys.stdin.buffer.read(1);a.close();c.close();s.close()'
        child = evidence_module.OwnedProcess([sys.executable, '-I', '-B', '-c', code], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, start_new_session=True)
        evidence = None
        try:
            port = int(child.stdout.readline())
            evidence = OwnedSockets(child, '127.0.0.1:' + str(port))
            end = time.monotonic() + 3
            while not evidence.rows and not evidence.failed.is_set() and time.monotonic() < end:
                evidence.failed.wait(.02)
            self.assertFalse(evidence.failed.is_set(), evidence.error)
            self.assertTrue(evidence.rows)
            self.assertIn('ESTABLISHED', evidence.rows[0]['target_states'])
        finally:
            if evidence:
                evidence.close()
            child.stdin.close()
            try:
                child.wait(timeout=2)
            except subprocess.TimeoutExpired:
                child.kill()
                child.wait(timeout=2)
            child.stdout.close()
        self.assertTrue(evidence.snapshot()['sampler_stopped'])


if __name__ == '__main__':
    unittest.main(verbosity=2)
