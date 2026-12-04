/* Manual-authorized Android baseline only: one fixed IPv4 TCP connect, no data.
 * This is an adb-shell network observation, not an app/VPN/Reality/TLS test. */
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <poll.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <sys/socket.h>
#include <time.h>
#include <unistd.h>

/* Two compiled profiles only; no runtime endpoint selection. */
#if defined(REL002_BASELINE_SG)
#define FIXED_IP "168.144.45.134"
#define FIXED_LABEL "sg-reality-8443"
#else
#define FIXED_IP "205.185.113.173"
#define FIXED_LABEL "us-reality-8443"
#endif

struct outcome { const char *result; int connect_calls; };

static int64_t monotonic_ms(void) {
    struct timespec now;
    if (clock_gettime(CLOCK_MONOTONIC, &now) != 0) return -1;
    return (int64_t)now.tv_sec * 1000 + now.tv_nsec / 1000000;
}

static const char *classify(int code) {
    switch (code) {
    case 0: return "connected";
    case ETIMEDOUT: return "timeout";
    case ECONNREFUSED: return "refused";
    case ENETUNREACH: case EHOSTUNREACH: return "unreachable";
    case EACCES: case EPERM: return "denied";
    default: return "error";
    }
}

static struct outcome probe_tcp(const struct sockaddr_in *target, int budget_ms) {
    struct outcome r = {"error", 0};
    int fd = -1, flags, code;
    int64_t start = monotonic_ms();
    if (start < 0 || budget_ms <= 0 || budget_ms > 5000) return r;
    fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) return r;
    flags = fcntl(fd, F_GETFL, 0);
    if (flags < 0 || fcntl(fd, F_SETFL, flags | O_NONBLOCK) != 0) goto done;
    r.connect_calls = 1;
    code = connect(fd, (const struct sockaddr *)target, sizeof(*target));
    if (code == 0) { r.result = "connected"; goto done; }
    if (errno != EINPROGRESS) { r.result = classify(errno); goto done; }
    for (;;) {
        int64_t now = monotonic_ms();
        if (now < start) goto done;
        int64_t left = (int64_t)budget_ms - (now - start);
        if (left <= 0) { r.result = "timeout"; goto done; }
        struct pollfd pending = {fd, POLLOUT, 0};
        code = poll(&pending, 1, (int)left);
        if (code < 0) {
            if (errno == EINTR) continue; /* Same absolute deadline, no connect retry. */
            goto done;
        }
        if (code == 0) { r.result = "timeout"; goto done; }
        now = monotonic_ms();
        if (now < start) goto done;
        if (now - start >= budget_ms) { r.result = "timeout"; goto done; }
        if (pending.revents & POLLNVAL) goto done;
        socklen_t size = sizeof(code);
        if (getsockopt(fd, SOL_SOCKET, SO_ERROR, &code, &size) != 0 || size != sizeof(code)) goto done;
        if (code == 0 && !(pending.revents & POLLOUT)) goto done;
        r.result = classify(code);
        goto done;
    }
done:
    close(fd);
    return r;
}

int main(int argc, char **argv) {
    (void)argv;
    if (argc != 1) {
        puts("{\"version\":1,\"target\":\"" FIXED_LABEL "\",\"result\":\"invalid_arguments\",\"connect_calls\":0}");
        return 2;
    }
    struct sockaddr_in target = {0};
    target.sin_family = AF_INET;
    target.sin_port = htons(8443);
    if (inet_pton(AF_INET, FIXED_IP, &target.sin_addr) != 1) return 2;
    /* Process deadline also bounds a lost adb transport. Default SIGALRM closes
     * descriptors on termination. Socket work has a 5s monotonic deadline. */
    sigset_t alarms;
    sigemptyset(&alarms);
    sigaddset(&alarms, SIGALRM);
    if (signal(SIGALRM, SIG_DFL) == SIG_ERR || sigprocmask(SIG_UNBLOCK, &alarms, NULL) != 0) return 2;
    alarm(6);
    struct outcome r = probe_tcp(&target, 5000);
    alarm(0);
    printf("{\"version\":1,\"target\":\"" FIXED_LABEL "\",\"result\":\"%s\",\"connect_calls\":%d}\n", r.result, r.connect_calls);
    /* A measured failure is a valid result. The authorized runner controls
     * whether a different, preplanned comparison target may follow it. */
    return r.connect_calls == 1 ? 0 : 2;
}
