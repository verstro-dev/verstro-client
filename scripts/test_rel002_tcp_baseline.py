"""Actual loopback/zero-payload checks; never dials the production endpoint."""
import json
from pathlib import Path
import socket
import subprocess
import tempfile
import unittest

SOURCE = Path(__file__).with_name('rel002_tcp_baseline.c')


class BaselineTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.tmp.cleanup)
        cls.binaries = {}
        if not SOURCE.exists():
            return
        root = Path(cls.tmp.name)
        common = ['cc', '-std=c11', '-D_POSIX_C_SOURCE=200809L',
                  '-Wall', '-Wextra', '-Werror']
        cls.binaries['fixed'] = root / 'fixed'
        subprocess.run(common + [str(SOURCE), '-o', str(cls.binaries['fixed'])], check=True, capture_output=True)
        harness = r'''
#include <sys/socket.h>
#include <poll.h>
#include <time.h>
#include <errno.h>
#include <unistd.h>
#include <stdlib.h>
static int calls, closes, mode;
static long ticks;
static int observed_connect(int fd, const struct sockaddr *addr, socklen_t len) {
  ++calls;
  if (mode) { errno=EINPROGRESS; return -1; }
  return connect(fd,addr,len);
}
static int observed_close(int fd) { ++closes; return close(fd); }
static int test_poll(struct pollfd *fds, nfds_t n, int ms) {
  if (!mode) return poll(fds,n,ms);
  if (mode==1) { ticks+=7; errno=EINTR; return -1; }
  if (mode==3) ticks+=100;
  fds[0].revents=POLLOUT; return 1;
}
static int test_clock(clockid_t id, struct timespec *ts) {
  if (!mode) return clock_gettime(id,ts);
  ts->tv_sec=0; ts->tv_nsec=ticks*1000000; return 0;
}
static int test_sockopt(int fd,int level,int opt,void *v,socklen_t *n) {
  if (mode==2) { *(int *)v=ECONNREFUSED; return 0; }
  return getsockopt(fd,level,opt,v,n);
}
#define connect observed_connect
#define close observed_close
#define poll test_poll
#define clock_gettime test_clock
#define getsockopt test_sockopt
#define main fixed_endpoint_main
#include SOURCE_PATH
#undef main
int main(int argc,char **argv) {
  if (argc!=3) return 2;
  mode=atoi(argv[1]);
  struct sockaddr_in target={0};
  target.sin_family=AF_INET; target.sin_port=htons((unsigned short)atoi(argv[2]));
  if (inet_pton(AF_INET,"127.0.0.1",&target.sin_addr)!=1) return 3;
  struct outcome r=probe_tcp(&target,20);
  printf("{\"result\":\"%s\",\"calls\":%d,\"closes\":%d}\n",r.result,calls,closes);
  return 0;
}
'''.replace('SOURCE_PATH', json.dumps(str(SOURCE)))
        f = root / 'harness.c'
        f.write_text(harness)
        cls.binaries['harness'] = root / 'harness'
        subprocess.run(common + [str(f), '-o', str(cls.binaries['harness'])], check=True, capture_output=True)
        # Intercept the production-shaped entrypoint before connect reaches the
        # kernel; verify the compiled address and result label together.
        route_harness = r'''
#include <arpa/inet.h>
#include <errno.h>
#include <string.h>
static int expected_route_connect(int fd, const struct sockaddr *a, socklen_t n) {
  (void)fd; (void)n;
  const struct sockaddr_in *v=(const struct sockaddr_in *)a;
  char ip[INET_ADDRSTRLEN];
  if (!inet_ntop(AF_INET,&v->sin_addr,ip,sizeof(ip)) ||
      v->sin_family!=AF_INET || ntohs(v->sin_port)!=8443 ||
      strcmp(ip,EXPECTED_IP)) { errno=EINVAL; return -1; }
  errno=ECONNREFUSED; return -1;
}
#define connect expected_route_connect
#include SOURCE_PATH
'''.replace('SOURCE_PATH', json.dumps(str(SOURCE)))
        f = root / 'route.c'
        f.write_text(route_harness)
        for profile, address in [('us', '205.185.113.173'), ('sg', '168.144.45.134')]:
            binary = root / ('route-' + profile)
            flags = ['-DREL002_BASELINE_SG=1'] if profile == 'sg' else []
            subprocess.run(common + flags + ['-DEXPECTED_IP=' + json.dumps(address), str(f), '-o', str(binary)],
                           check=True, capture_output=True)
            cls.binaries['route-' + profile] = binary

    def run_probe(self, mode, port):
        self.assertTrue(SOURCE.exists(), 'bounded native probe not implemented')
        r = subprocess.run([str(self.binaries['harness']), str(mode), str(port)],
                           capture_output=True, text=True, timeout=2)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(r.stderr, '')
        data = json.loads(r.stdout)
        self.assertEqual(data['calls'], 1, 'never reconnect')
        self.assertEqual(data['closes'], 1, 'always release the socket')
        return data

    def test_real_connect_closes_without_sending_application_data(self):
        with socket.socket() as server:
            server.bind(('127.0.0.1', 0))
            server.listen(2)
            server.settimeout(2)
            self.assertEqual(self.run_probe(0, server.getsockname()[1])['result'], 'connected')
            conn, _ = server.accept()
            with conn:
                self.assertEqual(conn.recv(1), b'', 'zero application payload')

    def test_real_refusal_is_not_success_and_is_not_retried(self):
        with socket.socket() as reservation:
            reservation.bind(('127.0.0.1', 0))
            port = reservation.getsockname()[1]
        # A bound non-listening macOS socket can drop SYNs. Release the reserved
        # port to test the kernel's closed-port refusal rather than a blackhole.
        self.assertEqual(self.run_probe(0, port)['result'], 'refused')

    def test_repeated_signal_interruptions_cannot_extend_absolute_deadline(self):
        self.assertEqual(self.run_probe(1, 1)['result'], 'timeout')

    def test_poll_ready_must_check_socket_error(self):
        self.assertEqual(self.run_probe(2, 1)['result'], 'refused')

    def test_late_poll_ready_cannot_be_reported_as_in_budget_success(self):
        self.assertEqual(self.run_probe(3, 1)['result'], 'timeout')

    def test_fixed_build_rejects_endpoint_or_other_arguments_before_any_dial(self):
        self.assertTrue(SOURCE.exists(), 'bounded native probe not implemented')
        for args in [['127.0.0.1', '443'], ['--help'], ['us']]:
            r = subprocess.run([str(self.binaries['fixed'])] + args, capture_output=True, text=True, timeout=2)
            self.assertEqual(r.returncode, 2)
            self.assertEqual(r.stderr, '')
            self.assertEqual(json.loads(r.stdout), {'version': 1, 'target': 'us-reality-8443',
                                                   'result': 'invalid_arguments', 'connect_calls': 0})

    def test_both_compiled_profiles_use_exact_address_port_and_label_without_network(self):
        for profile in ['us', 'sg']:
            r = subprocess.run([str(self.binaries['route-' + profile])], capture_output=True, text=True, timeout=2)
            self.assertEqual(r.returncode, 0, r.stderr)
            self.assertEqual(json.loads(r.stdout), {'version': 1, 'target': profile + '-reality-8443',
                                                   'result': 'refused', 'connect_calls': 1})
            for argument in ['us', 'sg', '127.0.0.1', '--target']:
                r = subprocess.run([str(self.binaries['route-' + profile]), argument],
                                   capture_output=True, text=True, timeout=2)
                self.assertEqual(r.returncode, 2)
                self.assertEqual(json.loads(r.stdout), {'version': 1, 'target': profile + '-reality-8443',
                                                       'result': 'invalid_arguments', 'connect_calls': 0})


if __name__ == '__main__':
    unittest.main()
