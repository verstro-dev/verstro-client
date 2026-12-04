import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import signal
import time
import tempfile
import unittest

SCRIPT = Path(__file__).with_name('with_android_registrant.py')


class AndroidRegistrantTest(unittest.TestCase):
    def fixture(self, root):
        scripts = root / 'scripts'
        scripts.mkdir()
        shutil.copy2(SCRIPT, scripts)
        config = root / '.dart_tool/package_config.json'
        config.parent.mkdir()
        original = json.dumps({'configVersion': 2, 'packages': [
            {'name': 'fixture_client', 'rootUri': '../', 'packageUri': 'lib/', 'languageVersion': '3.9'}
        ]}, indent=2).encode() + b'\n'
        config.write_bytes(original)
        return scripts / SCRIPT.name, config, original

    def test_release_child_sees_package_uri_and_original_is_restored_on_success_and_failure(self):
        for status in (0, 17):
            with self.subTest(exit_code=status), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                script, config, original = self.fixture(root)
                child = """import json,pathlib,sys
p=pathlib.Path('.dart_tool/package_config.json')
a=next(x for x in json.loads(p.read_text())['packages'] if x['name']=='verstro_build_registrant')
assert a['rootUri']=='flutter_build/' and a['packageUri']=='' and a['languageVersion']=='3.9'
assert pathlib.Path('.dart_tool/flutter_build/pubspec.yaml').is_file()
sys.exit(int(sys.argv[1]))
"""
                result = subprocess.run([sys.executable, str(script), '--', sys.executable, '-c', child, str(status)], cwd=root, capture_output=True, text=True)
                self.assertEqual(status, result.returncode, result.stderr)
                self.assertEqual(original, config.read_bytes())
                self.assertFalse((root / '.dart_tool/flutter_build/pubspec.yaml').exists())
                self.assertFalse((root / '.dart_tool/verstro-registrant.lock').exists())

    @unittest.skipUnless(os.name == 'posix', 'POSIX signal lifecycle')
    def test_parent_term_reaps_build_child_and_restores_configuration(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            script, config, original = self.fixture(root)
            config.chmod(0o600)
            child = "import os,pathlib,time,signal;assert signal.SIGTERM not in signal.pthread_sigmask(signal.SIG_BLOCK, []);pathlib.Path('child.pid').write_text(str(os.getpid()));time.sleep(120)"
            wrapper = subprocess.Popen([sys.executable, str(script), '--', sys.executable, '-c', child], cwd=root, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            try:
                deadline = time.monotonic() + 5
                while not (root / 'child.pid').exists() and time.monotonic() < deadline:
                    time.sleep(0.02)
                self.assertTrue((root / 'child.pid').exists())
                pid = int((root / 'child.pid').read_text())
                wrapper.terminate()
                output, errors = wrapper.communicate(timeout=15)
                self.assertEqual(128 + signal.SIGTERM, wrapper.returncode, output + errors)
                self.assertEqual(original, config.read_bytes())
                self.assertEqual(0o600, config.stat().st_mode & 0o777)
                self.assertFalse((root / '.dart_tool/flutter_build/pubspec.yaml').exists())
                self.assertFalse((root / '.dart_tool/verstro-registrant.lock').exists())
                with self.assertRaises(ProcessLookupError):
                    os.kill(pid, 0)
            finally:
                if wrapper.poll() is None:
                    wrapper.terminate()
                    wrapper.communicate(timeout=15)

    @unittest.skipUnless(os.name == 'posix', 'POSIX process groups')
    def test_term_retires_grandchild_even_after_group_leader_exits(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            script, config, original = self.fixture(root)
            grand = "import os,pathlib,signal,time;signal.signal(signal.SIGTERM,signal.SIG_IGN);pathlib.Path('grand.ready').write_text(str(os.getpid()));time.sleep(120)"
            child = "import os,pathlib,subprocess,sys,time;subprocess.Popen([sys.executable,'-c',sys.argv[1]]);pathlib.Path('child.pid').write_text(str(os.getpid()));time.sleep(120)"
            wrapper = subprocess.Popen([sys.executable, str(script), '--', sys.executable, '-c', child, grand], cwd=root, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            group = None
            try:
                deadline = time.monotonic() + 5
                while not (root / 'grand.ready').exists() and time.monotonic() < deadline:
                    time.sleep(0.02)
                self.assertTrue((root / 'grand.ready').exists())
                group = int((root / 'child.pid').read_text())
                grand_pid = int((root / 'grand.ready').read_text())
                wrapper.terminate()
                wrapper.wait(timeout=15)
                self.assertEqual(128 + signal.SIGTERM, wrapper.returncode)
                status = subprocess.run(['ps', '-p', str(grand_pid), '-o', 'stat='], capture_output=True, text=True).stdout.strip()
                self.assertTrue(not status or status.startswith('Z'), 'live build descendant survived cancellation')
                self.assertEqual(original, config.read_bytes())
                self.assertFalse((root / '.dart_tool/verstro-registrant.lock').exists())
            finally:
                if group is not None:
                    try:
                        os.killpg(group, signal.SIGKILL)
                    except ProcessLookupError:
                        pass
                if wrapper.poll() is None:
                    wrapper.terminate()
                    wrapper.wait(timeout=15)
                wrapper.communicate(timeout=15)

    def test_existing_generated_work_is_preserved(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            script, config, original = self.fixture(root)
            source = root / '.dart_tool/flutter_build/pubspec.yaml'
            source.parent.mkdir()
            source.write_text('existing work\n')
            result = subprocess.run([sys.executable, str(script), '--', sys.executable, '-c', 'raise Exception("must not run")'], cwd=root, capture_output=True, text=True)
            self.assertNotEqual(0, result.returncode)
            self.assertEqual(original, config.read_bytes())
            self.assertEqual('existing work\n', source.read_text())

    def test_concurrent_package_config_change_is_not_overwritten(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            script, config, _ = self.fixture(root)
            child = "from pathlib import Path;Path('.dart_tool/package_config.json').write_text('new work\\n')"
            result = subprocess.run([sys.executable, str(script), '--', sys.executable, '-c', child], cwd=root, capture_output=True, text=True)
            self.assertNotEqual(0, result.returncode)
            self.assertEqual('new work\n', config.read_text())


if __name__ == '__main__':
    unittest.main()
