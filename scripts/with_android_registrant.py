#!/usr/bin/env python3
"""Give Flutter's generated registrant a stable package URI for release builds."""
import json
import os
from pathlib import Path
import signal
import stat
import subprocess
import sys
import tempfile
import time
from urllib.parse import urljoin, urlparse
from urllib.request import url2pathname

NAME = 'verstro_build_registrant'
SIGNALS = tuple(s for s in (signal.SIGTERM, signal.SIGINT, getattr(signal, 'SIGHUP', None)) if s is not None)


class BuildCancelled(Exception):
    def __init__(self, number):
        self.number = number


def write_atomic(path, data, mode):
    with tempfile.NamedTemporaryFile(dir=path.parent, prefix='verstro-package-', delete=False) as stream:
        temporary = Path(stream.name)
        stream.write(data)
        os.fchmod(stream.fileno(), mode)
    try:
        os.replace(temporary, path)
    finally:
        if temporary.exists():
            temporary.unlink()


def group_has_live_members(group):
    # Darwin may return EPERM for signal 0 on a group of exited members.
    # Inspect only process metadata and require all live members to be ours.
    listing = subprocess.check_output(['ps', '-ax', '-o', 'pid=,pgid=,uid=,stat='], text=True)
    alive = False
    for line in listing.splitlines():
        fields = line.split()
        if len(fields) != 4:
            raise RuntimeError('cannot verify owned build process group')
        if int(fields[1]) == group and not fields[3].startswith('Z'):
            if int(fields[2]) != os.geteuid():
                raise RuntimeError('unexpected process owner in build group')
            alive = True
    return alive


def stop_build(child):
    if os.name != 'posix':
        if child.poll() is None:
            child.terminate()
        try:
            child.wait(timeout=5)
        except subprocess.TimeoutExpired:
            child.kill()
            child.wait(timeout=5)
        return
    for number in (signal.SIGTERM, signal.SIGKILL):
        try:
            os.killpg(child.pid, number)
        except ProcessLookupError:
            pass
        except PermissionError:
            if group_has_live_members(child.pid):
                raise
        deadline = time.monotonic() + 5
        while time.monotonic() < deadline:
            child.poll()
            if not group_has_live_members(child.pid):
                child.wait(timeout=5)
                return
            time.sleep(0.05)
    raise RuntimeError('owned build group still active; keep generated configuration locked')


def run(command):
    root = Path(__file__).resolve().parents[1]
    if Path.cwd().resolve() != root or not command:
        raise RuntimeError('run from the client root with a release build command')
    config = root / '.dart_tool/package_config.json'
    if not config.is_file() or config.is_symlink():
        raise RuntimeError('run flutter pub get before the release wrapper')
    lock = config.parent / 'verstro-registrant.lock'
    pubspec = root / '.dart_tool/flutter_build/pubspec.yaml'
    original = prepared = owned_pubspec = child = None
    owned_lock = False
    result = None
    cleanup_errors = []
    cancellation = {'number': None, 'running': False}

    def cancel(number, _frame):
        cancellation['number'] = number
        if cancellation['running']:
            raise BuildCancelled(number)

    old_handlers = {s: signal.signal(s, cancel) for s in SIGNALS}
    try:
        lock.mkdir()
        owned_lock = True
        original = config.read_bytes()
        original_mode = stat.S_IMODE(config.stat().st_mode)
        data = json.loads(original)
        if data.get('configVersion') != 2 or any(p['name'] == NAME for p in data['packages']):
            raise RuntimeError('unexpected package configuration; preserve it')
        mains = []
        for package in data['packages']:
            uri = urlparse(urljoin(config.as_uri(), package['rootUri']))
            if uri.scheme == 'file' and uri.netloc in ('', 'localhost') and Path(url2pathname(uri.path)).resolve() == root:
                mains.append(package)
        if len(mains) != 1:
            raise RuntimeError('client root must resolve to exactly one package')
        language = mains[0]['languageVersion']
        if pubspec.exists() or pubspec.is_symlink():
            raise RuntimeError('generated build pubspec already exists; preserve it')
        pubspec.parent.mkdir(parents=True, exist_ok=True)
        body = (f'name: {NAME}\npublish_to: none\nenvironment:\n  sdk: ">={language}.0 <4.0.0"\n').encode()
        with pubspec.open('xb') as stream:
            stream.write(body)
        owned_pubspec = body
        data['packages'].append({'name': NAME, 'rootUri': 'flutter_build/', 'packageUri': '', 'languageVersion': language})
        prepared = (json.dumps(data, indent=2) + '\n').encode()
        write_atomic(config, prepared, original_mode)
        environment = {**os.environ, 'GRADLE_OPTS': os.environ.get('GRADLE_OPTS', '') + ' -Dorg.gradle.daemon=false'}
        if cancellation['number'] is not None:
            raise BuildCancelled(cancellation['number'])
        child = subprocess.Popen(command, env=environment, start_new_session=os.name == 'posix')
        cancellation['running'] = True
        if cancellation['number'] is not None:
            raise BuildCancelled(cancellation['number'])
        result = child.wait()
    finally:
        cancellation['running'] = False
        try:
            safe_to_restore = True
            if child is not None:
                try:
                    if child.poll() is None or (os.name == 'posix' and group_has_live_members(child.pid)):
                        stop_build(child)
                except Exception as error:
                    safe_to_restore = False
                    cleanup_errors.append(f'owned build group not confirmed stopped ({type(error).__name__}); configuration and lock retained')
            if safe_to_restore and prepared is not None:
                try:
                    if config.is_file() and config.read_bytes() == prepared:
                        write_atomic(config, original, original_mode)
                    else:
                        cleanup_errors.append('package configuration changed; preserved other work')
                except OSError:
                    cleanup_errors.append('package configuration restoration failed')
            if safe_to_restore and owned_pubspec is not None:
                try:
                    if pubspec.is_file() and pubspec.read_bytes() == owned_pubspec:
                        pubspec.unlink()
                    else:
                        cleanup_errors.append('generated pubspec changed; preserved other work')
                except OSError:
                    cleanup_errors.append('generated pubspec cleanup failed')
            if safe_to_restore and owned_lock:
                try:
                    lock.rmdir()
                except OSError:
                    cleanup_errors.append('release lock cleanup failed')
        finally:
            for number, handler in old_handlers.items():
                signal.signal(number, handler)
        if cleanup_errors:
            raise RuntimeError('; '.join(cleanup_errors))
    if cancellation['number'] is not None:
        raise BuildCancelled(cancellation['number'])
    return result


if __name__ == '__main__':
    args = sys.argv[1:]
    if args[:1] == ['--']:
        args = args[1:]
    try:
        sys.exit(run(args))
    except BuildCancelled as error:
        print('ERROR: release build cancelled; owned build group stopped and generated configuration restored', file=sys.stderr)
        sys.exit(128 + error.number)
    except Exception as error:
        print(f'ERROR: {error}', file=sys.stderr)
        sys.exit(1)
