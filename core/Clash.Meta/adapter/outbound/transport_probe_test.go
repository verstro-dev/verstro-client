package outbound

import (
	"context"
	"crypto/x509"
	"errors"
	"io"
	"net"
	"strings"
	"syscall"
	"testing"
	"time"

	tlsC "github.com/metacubex/mihomo/component/tls"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	"github.com/metacubex/mihomo/log"
)

type transportPoisonError struct{}

func (transportPoisonError) Error() string { panic("raw error must not be inspected") }

type transportPoisonTimeout struct{ transportPoisonError }

func (transportPoisonTimeout) Timeout() bool   { return true }
func (transportPoisonTimeout) Temporary() bool { return false }

type transportWrap struct{ err error }

func (transportWrap) Error() string   { panic("wrapped raw error must not be inspected") }
func (w transportWrap) Unwrap() error { return w.err }

func TestTransportProbeTypedErrorsNeverReadRawText(t *testing.T) {
	for _, c := range []struct {
		err  error
		want string
	}{
		{nil, "returned"}, {transportPoisonError{}, "unknown"}, {transportPoisonTimeout{}, "timeout"},
		{context.Canceled, "canceled"}, {context.DeadlineExceeded, "timeout"}, {tlsC.ErrRealityAuthentication, "reality_auth_rejected"},
		{io.EOF, "eof"}, {io.ErrUnexpectedEOF, "unexpected_eof"}, {net.ErrClosed, "closed"},
		{syscall.EPERM, "permission"}, {syscall.EACCES, "permission"}, {syscall.ECONNREFUSED, "refused"},
		{syscall.ECONNRESET, "reset"}, {syscall.ENETUNREACH, "unreachable"}, {syscall.EHOSTUNREACH, "unreachable"}, {syscall.EPIPE, "broken_pipe"},
		{x509.UnknownAuthorityError{}, "certificate_authority"}, {x509.HostnameError{}, "certificate_hostname"}, {x509.CertificateInvalidError{}, "certificate_invalid"},
		{&net.DNSError{Err: "private-canary", Name: "private-canary"}, "dns"},
		{errors.New("REALITY authentication failed private-canary"), "unknown"},
	} {
		if got := transportProbeError(c.err); got != c.want {
			t.Fatalf("category=%s expected=%s", got, c.want)
		}
		if c.err != nil {
			if got := transportProbeError(transportWrap{c.err}); got != c.want {
				t.Fatalf("wrapped category=%s expected=%s", got, c.want)
			}
		}
	}
}

func TestTransportProbeStrictCompileAndScopeGate(t *testing.T) {
	m := &C.Metadata{NetWork: C.TCP, Host: "dl.verstro.com", DstPort: 443}
	want := ""
	if features.TransportProbe {
		want = "[VERSTRO_TRANSPORT_STAGE v1] tcp_connect entered"
	}
	if got := transportProbeEvent(m, "ONLY_APPROVED_SG", "tcp", "tcp_connect", true, nil); got != want {
		t.Fatal("compile gate")
	}
	for _, host := range []string{"", "private-canary", "dl.verstro.com.evil", "dl.verstro.com."} {
		wrong := *m
		wrong.Host = host
		if transportProbeEvent(&wrong, "ONLY_APPROVED_SG", "tcp", "tcp_connect", true, nil) != "" {
			t.Fatal("host gate")
		}
	}
	wrong := *m
	wrong.NetWork = C.UDP
	if transportProbeEvent(&wrong, "ONLY_APPROVED_SG", "tcp", "tcp_connect", true, nil) != "" {
		t.Fatal("UDP gate")
	}
	wrong = *m
	wrong.DstPort = 80
	if transportProbeEvent(&wrong, "ONLY_APPROVED_SG", "tcp", "tcp_connect", true, nil) != "" {
		t.Fatal("port gate")
	}
	if transportProbeEvent(nil, "ONLY_APPROVED_SG", "tcp", "tcp_connect", true, nil) != "" {
		t.Fatal("nil gate")
	}
	for _, route := range []string{"GLOBAL", "OTHER", "ONLY_APPROVED_SG.evil"} {
		if transportProbeEvent(m, route, "tcp", "tcp_connect", true, nil) != "" {
			t.Fatal("route gate")
		}
	}
	for _, network := range []string{"grpc", "xhttp", "ws"} {
		if transportProbeEvent(m, "ONLY_APPROVED_SG", network, "tcp_connect", true, nil) != "" {
			t.Fatal("network gate")
		}
	}
	if transportProbeEvent(m, "ONLY_APPROVED_SG", "tcp", "private-canary", true, nil) != "" {
		t.Fatal("stage gate")
	}
}

func TestTransportProbeRealVlessBoundariesBeforeErrorFlattening(t *testing.T) {
	for _, phase := range []string{"tcp_connect", "stream_setup"} {
		t.Run(phase, func(t *testing.T) {
			sub := log.Subscribe()
			defer log.UnSubscribe(sub)
			v, err := NewVless(VlessOption{Name: "ONLY_APPROVED_SG", Server: "private-server", Port: 8443, UUID: "00000000-0000-0000-0000-000000000001", TLS: true})
			if err != nil {
				t.Fatal(err)
			}
			conn := &traceConn{}
			if phase == "tcp_connect" {
				v.dialer = traceDialer{err: traceTimeout{}}
			} else {
				v.dialer = traceDialer{conn: conn}
			}
			_, err = v.DialContext(context.Background(), &C.Metadata{NetWork: C.TCP, Host: "dl.verstro.com", DstPort: 443})
			if err == nil || (phase == "stream_setup" && !conn.closed) {
				t.Fatal("failure or cleanup changed")
			}
			var rows []string
			timer := time.NewTimer(100 * time.Millisecond)
			defer timer.Stop()
		drain:
			for {
				select {
				case event := <-sub:
					if strings.HasPrefix(event.Payload, "[VERSTRO_TRANSPORT_STAGE v1] ") {
						rows = append(rows, event.Payload)
					}
				case <-timer.C:
					break drain
				}
			}
			var want []string
			if features.TransportProbe {
				want = []string{"[VERSTRO_TRANSPORT_STAGE v1] tcp_connect entered"}
				if phase == "tcp_connect" {
					want = append(want, "[VERSTRO_TRANSPORT_STAGE v1] tcp_connect timeout")
				} else {
					want = append(want, "[VERSTRO_TRANSPORT_STAGE v1] tcp_connect returned", "[VERSTRO_TRANSPORT_STAGE v1] stream_setup entered", "[VERSTRO_TRANSPORT_STAGE v1] stream_setup timeout")
				}
			}
			if strings.Join(rows, "\n") != strings.Join(want, "\n") {
				t.Fatalf("native stages %v", rows)
			}
		})
	}
}
