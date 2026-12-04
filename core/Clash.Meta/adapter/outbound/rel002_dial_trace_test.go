package outbound

import (
	"context"
	"errors"
	C "github.com/metacubex/mihomo/constant"
	"net"
	"net/netip"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

func traceMetadata() *C.Metadata {
	return &C.Metadata{NetWork: C.TCP, Host: "www.cloudflare.com", DstPort: 443}
}

type traceTimeout struct{}

func (traceTimeout) Error() string   { return "private-credential-canary" }
func (traceTimeout) Timeout() bool   { return true }
func (traceTimeout) Temporary() bool { return false }

func TestRel002TraceDefaultDisabledDeadlineAndPrivacy(t *testing.T) {
	now := time.Now()
	var rows []string
	s := newRel002DialTracer(func() time.Time { return now }, func(row string) { rows = append(rows, row) })
	s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", traceTimeout{})
	if len(rows) != 0 {
		t.Fatal("default enabled")
	}
	s.setDeadline(now.Add(time.Minute))
	s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", traceTimeout{})
	s.record(traceMetadata(), "sgp-1-reality", "tcp", "stream_setup", errors.New("private-credential-canary"))
	s.record(traceMetadata(), "sgp-1-reality", "tcp", "stream_setup", nil)
	want := []string{"[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality tcp_connect timeout", "[VERSTRO_REL002_STAGE v1] sgp-1-reality stream_setup error", "[VERSTRO_REL002_STAGE v1] sgp-1-reality stream_setup returned"}
	if strings.Join(rows, "\n") != strings.Join(want, "\n") {
		t.Fatal(rows)
	}
	now = now.Add(time.Minute)
	s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", nil)
	if len(rows) != 3 {
		t.Fatal("late event")
	}
	s.setDeadline(now.Add(time.Minute))
	s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", nil)
	if len(rows) != 3 {
		t.Fatal("extended first deadline")
	}
}

func TestRel002TraceRejectsOtherTargetsRoutesNetworksAndStages(t *testing.T) {
	now := time.Now()
	n := 0
	s := newRel002DialTracer(func() time.Time { return now }, func(string) { n++ })
	s.setDeadline(now.Add(time.Minute))
	for _, host := range []string{"evil.www.cloudflare.com", "www.cloudflare.com.evil", "private-canary", ""} {
		m := traceMetadata()
		m.Host = host
		s.record(m, "us-buyvm-1-reality", "", "tcp_connect", nil)
	}
	m := traceMetadata()
	m.NetWork = C.UDP
	s.record(m, "us-buyvm-1-reality", "", "tcp_connect", nil)
	m = traceMetadata()
	m.DstPort = 80
	s.record(m, "us-buyvm-1-reality", "", "tcp_connect", nil)
	s.record(nil, "us-buyvm-1-reality", "", "tcp_connect", nil)
	for _, route := range []string{"GLOBAL", "unknown", "private-canary", "us-buyvm-1-ss"} {
		s.record(traceMetadata(), route, "", "tcp_connect", nil)
	}
	for _, network := range []string{"grpc", "xhttp", "ws"} {
		s.record(traceMetadata(), "us-buyvm-1-reality", network, "tcp_connect", nil)
	}
	s.record(traceMetadata(), "us-buyvm-1-reality", "", "tls_success", nil)
	if n != 0 {
		t.Fatal("non-scoped observation")
	}
}

func TestRel002TraceBudgetConcurrentAndCloseCannotReopen(t *testing.T) {
	now := time.Now()
	var n atomic.Int32
	s := newRel002DialTracer(func() time.Time { return now }, func(string) { n.Add(1) })
	s.setDeadline(now.Add(time.Minute))
	var wg sync.WaitGroup
	for i := 0; i < 128; i++ {
		wg.Add(1)
		go func() { defer wg.Done(); s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", nil) }()
	}
	wg.Wait()
	if n.Load() != 16 {
		t.Fatal(n.Load())
	}
	s.setDeadline(now.Add(2 * time.Minute))
	s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", nil)
	s.setDeadline(time.Time{})
	s.setDeadline(now.Add(time.Minute))
	s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", nil)
	if n.Load() != 16 {
		t.Fatal("budget or closure reopened")
	}
}

type traceDialer struct {
	err  error
	conn net.Conn
}

func (d traceDialer) DialContext(context.Context, string, string) (net.Conn, error) {
	return d.conn, d.err
}
func (d traceDialer) ListenPacket(context.Context, string, string, netip.AddrPort) (net.PacketConn, error) {
	return nil, errors.New("not used")
}
func TestRel002RealVlessDialFailureHasLeafAndExactPhaseWithoutChangingError(t *testing.T) {
	old := privateRel002DialTrace
	defer func() { privateRel002DialTrace = old }()
	var rows []string
	now := time.Now()
	privateRel002DialTrace = newRel002DialTracer(func() time.Time { return now }, func(s string) { rows = append(rows, s) })
	privateRel002DialTrace.setDeadline(now.Add(time.Minute))
	v := &Vless{Base: NewBase(BaseOption{Name: "us-buyvm-1-reality", Addr: "private-server:8443"}), option: &VlessOption{}}
	v.dialer = traceDialer{err: traceTimeout{}}
	_, err := v.DialContext(context.Background(), traceMetadata())
	if err == nil || err.Error() != "private-server:8443 connect error: private-credential-canary" {
		t.Fatal("legacy error changed")
	}
	if len(rows) != 1 || rows[0] != "[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality tcp_connect timeout" {
		t.Fatal(rows)
	}
}

type traceConn struct{ closed bool }

func (*traceConn) Read([]byte) (int, error)         { return 0, traceTimeout{} }
func (*traceConn) Write(p []byte) (int, error)      { return len(p), nil }
func (c *traceConn) Close() error                   { c.closed = true; return nil }
func (*traceConn) LocalAddr() net.Addr              { return &net.TCPAddr{} }
func (*traceConn) RemoteAddr() net.Addr             { return &net.TCPAddr{} }
func (*traceConn) SetDeadline(time.Time) error      { return nil }
func (*traceConn) SetReadDeadline(time.Time) error  { return nil }
func (*traceConn) SetWriteDeadline(time.Time) error { return nil }
func TestRel002RealVlessStreamFailureIsDistinctAndKeepsConnectionCleanup(t *testing.T) {
	old := privateRel002DialTrace
	defer func() { privateRel002DialTrace = old }()
	now := time.Now()
	var rows []string
	privateRel002DialTrace = newRel002DialTracer(func() time.Time { return now }, func(s string) { rows = append(rows, s) })
	privateRel002DialTrace.setDeadline(now.Add(time.Minute))
	v, err := NewVless(VlessOption{Name: "us-buyvm-1-reality", Server: "private-server", Port: 8443, UUID: "00000000-0000-0000-0000-000000000001", TLS: true})
	if err != nil {
		t.Fatal(err)
	}
	conn := &traceConn{}
	v.dialer = traceDialer{conn: conn}
	_, err = v.DialContext(context.Background(), traceMetadata())
	if err == nil || !conn.closed {
		t.Fatal("expected existing failure/cleanup")
	}
	if len(rows) != 2 || rows[0] != "[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality tcp_connect returned" || rows[1] != "[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality stream_setup timeout" {
		t.Fatal(rows)
	}
}
func TestRel002TraceRejectsInvalidDeadlineOrBackwardClock(t *testing.T) {
	now := time.Now()
	for _, until := range []time.Time{now, now.Add(-time.Second), now.Add(10*time.Minute + time.Nanosecond)} {
		n := 0
		s := newRel002DialTracer(func() time.Time { return now }, func(string) { n++ })
		s.setDeadline(until)
		s.setDeadline(now.Add(time.Minute))
		s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", nil)
		if n != 0 {
			t.Fatal("invalid deadline reopened")
		}
	}
	n := 0
	s := newRel002DialTracer(func() time.Time { return now }, func(string) { n++ })
	s.setDeadline(now.Add(time.Minute))
	now = now.Add(-time.Second)
	s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", nil)
	if n != 0 {
		t.Fatal("backward clock")
	}
}

func TestRel002CloseWaitsForEnteredEmitAndNoMarkerAfterReturn(t *testing.T) {
	now := time.Now()
	entered := make(chan struct{})
	release := make(chan struct{})
	done := make(chan struct{})
	closed := make(chan struct{})
	var returned, late atomic.Bool
	s := newRel002DialTracer(func() time.Time { return now }, func(string) {
		close(entered)
		<-release
		if returned.Load() {
			late.Store(true)
		}
	})
	s.setDeadline(now.Add(time.Minute))
	go func() { s.record(traceMetadata(), "us-buyvm-1-reality", "", "tcp_connect", nil); close(done) }()
	<-entered
	go func() { s.setDeadline(time.Time{}); returned.Store(true); close(closed) }()
	select {
	case <-closed:
		t.Error("close returned before entered emit completed")
	case <-time.After(20 * time.Millisecond):
	}
	close(release)
	<-done
	<-closed
	if late.Load() {
		t.Fatal("old marker written after close returned")
	}
}
