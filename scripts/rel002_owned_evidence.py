"""Bounded local diagnostics for the standalone REL-002 core; never a probe."""

import os
import selectors
import signal
import subprocess
import threading
import time

STATES = frozenset('CLOSED BOUND LISTEN SYN_SENT SYN_RCVD ESTABLISHED CLOSE_WAIT FIN_WAIT_1 FIN_WAIT_2 CLOSING LAST_ACK TIME_WAIT'.split())


class OwnedProcess(subprocess.Popen):
    """Every poll/wait shares the sampling fence, keeping an exited PID reserved."""

    def __init__(self, *args, **kwargs):
        self.ownership = threading.RLock()
        super().__init__(*args, **kwargs)

    def poll(self):
        with self.ownership:
            return super().poll()

    def wait(self, timeout=None):
        with self.ownership:
            return super().wait(timeout=timeout)


class OwnedToolFailure(ValueError):
    def __init__(self, code, cleanup):
        super().__init__(code)
        self.cleanup_errors = cleanup


def _bounded_lsof(pid):
    proc = selector = result = None
    primary = None
    cleanup = []
    try:
        proc = subprocess.Popen(
            ['/usr/sbin/lsof', '-nP', '-a', '-p', str(pid), '-iTCP', '-F', 'pfnT'],
            stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, start_new_session=True)
        selector = selectors.DefaultSelector()
        buffers = {proc.stdout: bytearray(), proc.stderr: bytearray()}
        limits = {proc.stdout: 65536, proc.stderr: 4096}
        deadline = time.monotonic() + 1
        for stream in buffers:
            os.set_blocking(stream.fileno(), False)
            selector.register(stream, selectors.EVENT_READ)
        while selector.get_map():
            left = deadline - time.monotonic()
            if left <= 0:
                raise ValueError('owned_socket_read')
            for key, _ in selector.select(min(.05, left)):
                stream = key.fileobj
                data = os.read(stream.fileno(), min(4096, limits[stream]+1-len(buffers[stream])))
                if not data:
                    selector.unregister(stream)
                    continue
                buffers[stream].extend(data)
                if len(buffers[stream]) > limits[stream]:
                    raise ValueError('owned_socket_read')
        code = proc.wait(timeout=max(.01, deadline-time.monotonic()))
        result = subprocess.CompletedProcess(proc.args, code, bytes(buffers[proc.stdout]), bytes(buffers[proc.stderr]))
    except BaseException:
        primary = 'owned_socket_read'
    finally:
        if selector is not None:
            try: selector.close()
            except BaseException: cleanup.append('tool_selector_close')
        if proc is not None:
            running = True
            try: running = proc.poll() is None
            except BaseException: cleanup.append('tool_poll')
            if running:
                try: os.killpg(proc.pid, signal.SIGTERM)
                except ProcessLookupError: pass
                except BaseException: cleanup.append('tool_term')
                try: proc.wait(timeout=.15)
                except BaseException:
                    try: os.killpg(proc.pid, signal.SIGKILL)
                    except ProcessLookupError: pass
                    except BaseException: cleanup.append('tool_kill')
                    try: proc.wait(timeout=1)
                    except BaseException: cleanup.append('tool_wait')
            for stream in (proc.stdout, proc.stderr):
                if stream is not None:
                    try: stream.close()
                    except BaseException: cleanup.append('tool_pipe_close')
    if primary or cleanup:
        raise OwnedToolFailure(primary or 'owned_socket_cleanup', cleanup) from None
    return result


def parse_sockets(raw, pid, endpoint):
    if not isinstance(raw, bytes) or len(raw) > 65536:
        raise ValueError('owned_socket_schema')
    states = set()
    owner = False
    name = state = None

    def finish():
        if name and name.endswith('->' + endpoint):
            if state not in STATES:
                raise ValueError('owned_socket_schema')
            states.add(state)

    try:
        for line in raw.decode('utf-8').splitlines():
            if line.startswith('p'):
                finish()
                if line != 'p' + str(pid):
                    raise ValueError('owned_socket_schema')
                owner = True
                name = state = None
            elif line.startswith('f'):
                finish()
                if not owner:
                    raise ValueError('owned_socket_schema')
                name = state = None
            elif line.startswith('n'):
                if not owner:
                    raise ValueError('owned_socket_schema')
                name = line[1:]
            elif line.startswith('TST='):
                state = line[4:]
        finish()
    except UnicodeError:
        raise ValueError('owned_socket_schema') from None
    return {'target_states': sorted(states)}


def classify_event(row):
    if not isinstance(row, dict) or row.get('method') != 'message':
        return None
    message = row.get('data')
    if not isinstance(message, dict) or message.get('type') != 'log':
        return None
    event = message.get('data')
    text = event.get('Payload') if isinstance(event, dict) else None
    if not isinstance(text, str):
        return None
    if len(text) > 8192:
        raise ValueError('owned_event_bound')
    prefix = '[VERSTRO_TRANSPORT_STAGE v1] '
    if text.startswith(prefix):
        parts = text[len(prefix):].split(' ')
        if len(parts) == 2 and parts[0] in ('tcp_connect', 'stream_setup') and parts[1] in (
                'entered', 'returned', 'canceled', 'timeout', 'reality_auth_rejected', 'eof',
                'unexpected_eof', 'closed', 'permission', 'refused', 'reset', 'unreachable',
                'broken_pipe', 'certificate_authority', 'certificate_hostname',
                'certificate_invalid', 'dns', 'unknown'):
            return 'native_' + '_'.join(parts)
        return None
    marker = ' --> dl.verstro.com:443 error: '
    if text.startswith('[TCP] dial ONLY_APPROVED_SG ') and marker in text:
        error = text.partition(marker)[2].lower()
        for suffix, code in [('i/o timeout', 'timeout'), ('context deadline exceeded', 'timeout'),
                             ('connection refused', 'refused'), ('connection reset by peer', 'reset'),
                             ('eof', 'eof')]:
            if error.endswith(suffix):
                return 'dial_reported_' + code
        return 'dial_reported_error'
    source, separator, tail = text.partition(' --> dl.verstro.com:443')
    if source.startswith('[TCP] ') and separator and tail in (
            ' match Match using ONLY_APPROVED_SG', ' match Match using [ONLY_APPROVED_SG]'):
        return 'route_returned'
    return None


class OwnedSockets:
    """Read TCP metadata of our still-live new process group, never send traffic.

    An ESTABLISHED observation proves only a kernel TCP snapshot. A missing row
    is unobserved, never proof that TCP did not connect or Reality was rejected.
    """

    def __init__(self, child, endpoint='168.144.45.134:8443'):
        if not isinstance(child, OwnedProcess) or child.pid <= 1 or child.poll() is not None or os.getpgid(child.pid) != child.pid:
            raise ValueError('owned_process_required')
        self.child, self.endpoint = child, endpoint
        self.started = time.monotonic()
        self.stop = threading.Event()
        self.failed = threading.Event()
        self.rows = []
        self.error = None
        self.cleanup_errors = []
        self.thread = threading.Thread(target=self.work)
        self.thread.start()

    def work(self):
        try:
            while not self.stop.is_set():
                if len(self.rows) >= 220 or time.monotonic() - self.started >= 215:
                    raise ValueError('owned_socket_bound')
                # No other thread can reap this child between the identity
                # check and lsof completion; a zombie still reserves its PID.
                with self.child.ownership:
                    if self.child.poll() is not None or self.stop.is_set():
                        return
                    if os.getpgid(self.child.pid) != self.child.pid:
                        raise ValueError('owned_process_required')
                    result = _bounded_lsof(self.child.pid)
                    if result.returncode not in (0, 1) or result.stderr:
                        raise ValueError('owned_socket_read')
                    if self.stop.is_set() or self.child.poll() is not None:
                        return
                    row = parse_sockets(result.stdout, self.child.pid, self.endpoint)
                row['at_seconds'] = time.monotonic() - self.started
                self.rows.append(row)
                self.stop.wait(1)
        except BaseException as error:
            self.error = error.args[0] if isinstance(error, ValueError) else 'owned_socket_read'
            self.cleanup_errors = list(error.cleanup_errors) if isinstance(error, OwnedToolFailure) else []
            self.failed.set()

    def close(self):
        self.stop.set()
        self.thread.join(3)
        if self.thread.is_alive():
            raise ValueError('owned_socket_cleanup')

    def snapshot(self):
        return {'rows': list(self.rows), 'error': self.error, 'cleanup_errors': list(self.cleanup_errors),
                'sampler_stopped': not self.thread.is_alive()}
