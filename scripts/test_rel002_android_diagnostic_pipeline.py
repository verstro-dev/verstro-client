import json
import os
from pathlib import Path
import subprocess
import tempfile
from types import SimpleNamespace
import unittest

from rel002_android_diagnostic_reader import argv, read_snapshot, PREFIX

STATUS = 'VERSTRO_REL002_READ_STATUS '
ROW = {'target': 'www.cloudflare.com', 'transport': 'tcp', 'route': 'unknown',
       'phase': 'dial', 'result': 'timeout'}


class PipelineTests(unittest.TestCase):
    def snapshot(self, stdout=b'', stderr=b'', code=0):
        return read_snapshot('test-device', '1234', '10-22 12:08:38.000',
                             runner=lambda *a, **kw: SimpleNamespace(
                                 stdout=stdout, stderr=stderr, returncode=code))

    def test_adb_failure_and_stderr_are_classified_without_raw_strings(self):
        result = self.snapshot(stderr=b'private-credential-canary', code=7)
        self.assertEqual((result['stage'], result['reason'], result['exit_code']),
                         ('adb_command', 'command_failed', 7))
        self.assertNotIn('canary', json.dumps(result))
        result = self.snapshot(stderr=b'private-canary')
        self.assertEqual(result['reason'], 'stderr_present')

    def test_timeout_is_distinct_without_command_or_payload_echo(self):
        def timeout(*args, **kwargs):
            raise subprocess.TimeoutExpired('private-canary', 20)
        result = read_snapshot('test-device', '1234', '10-22 12:08:38.000', runner=timeout)
        self.assertEqual((result['stage'], result['reason']), ('adb_command', 'timeout'))
        self.assertNotIn('canary', json.dumps(result))

    def test_remote_failure_empty_selection_and_bad_envelope_are_distinct(self):
        for stdout, stage, reason, code in [
            (STATUS + 'logcat_failed 5\n', 'logcat', 'command_failed', 5),
            (STATUS + 'ok 0\n\n', 'selection', 'no_records', 0),
            ('private-canary', 'validation', 'missing_status', 0),
        ]:
            result = self.snapshot(stdout=stdout.encode())
            self.assertFalse(result['available'])
            self.assertEqual((result['stage'], result['reason'], result['exit_code']),
                             (stage, reason, code))
            self.assertNotIn('canary', json.dumps(result))

    def test_schema_failure_is_reported_without_exporting_invalid_record(self):
        payload = STATUS + 'ok 0\n' + PREFIX + json.dumps(dict(ROW, token='private-canary'))
        result = self.snapshot(stdout=payload.encode())
        self.assertEqual((result['stage'], result['reason']), ('validation', 'schema_mismatch'))
        self.assertEqual(result['records'], [])
        self.assertNotIn('canary', json.dumps(result))

    def test_success_accepts_only_fixed_record_and_capture_states(self):
        marker = {'target': None, 'transport': 'unknown', 'route': 'unknown',
                  'phase': 'capture', 'result': 'started'}
        payload = STATUS + 'ok 0\n' + PREFIX + json.dumps(marker) + '\n' + PREFIX + json.dumps(ROW)
        result = self.snapshot(stdout=payload.encode())
        self.assertTrue(result['available'])
        self.assertEqual(result['records'], [marker, ROW])

    def test_input_identity_failure_does_not_invoke_runner(self):
        for serial, pid, since in [('bad;id', '1234', '10-22 12:08:38.000'),
                                   ('test-device', '0', '10-22 12:08:38.000')]:
            called = []
            result = read_snapshot(serial, pid, since, runner=lambda *a, **kw: called.append(a))
            self.assertFalse(called)
            self.assertEqual(result['stage'], 'input')

    def test_exact_remote_shell_preserves_logcat_status_and_filters_before_export(self):
        # Execute the real shell expression with a local synthetic logcat only.
        with tempfile.TemporaryDirectory() as directory:
            folder = Path(directory)
            fake = folder / 'logcat'
            fake.write_text('#!/bin/sh\ncat "$DIAG_FIXTURE"\nprintf "private-stderr-canary" >&2\nexit "$DIAG_EXIT"\n')
            fake.chmod(0o700)
            fixture = folder / 'fixture.txt'
            fixture.write_text('unrelated-private-canary\n' + PREFIX + json.dumps(ROW) + '\n')
            env = dict(os.environ, PATH=str(folder) + os.pathsep + os.environ['PATH'],
                       DIAG_FIXTURE=str(fixture), DIAG_EXIT='0')
            command = argv('test-device', '1234', '10-22 12:08:38.000')[-1]
            for code in [0, 9]:
                env['DIAG_EXIT'] = str(code)
                result = subprocess.run(['/bin/sh', '-c', command], env=env,
                                        capture_output=True, timeout=10)
                self.assertEqual(result.returncode, 0)
                self.assertNotIn(b'canary', result.stdout)
                self.assertFalse(result.stderr)
                projected = self.snapshot(stdout=result.stdout)
                self.assertEqual(projected['available'], code == 0)
                if code:
                    self.assertEqual((projected['stage'], projected['exit_code']), ('logcat', 9))


if __name__ == '__main__':
    unittest.main()
