package outbound

import (
	"context"
	"crypto/tls"
	"crypto/x509"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"slices"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/buf"
	N "github.com/metacubex/mihomo/common/net"
	C "github.com/metacubex/mihomo/constant"
)

// Real VLESS framing and extended-buffer paths, with only a local pipe peer.
// Removing the observer attachment (or allowing Copy to unwrap it early) must fail.
func TestRel002VlessFirstIOSeesResponseFailureAfterSuccessfulSetup(t *testing.T) {
	for _, buffered := range []bool{false, true} {
		t.Run(map[bool]string{false: "bytes", true: "buffers"}[buffered], func(t *testing.T) {
			old := privateRel002DialTrace
			defer func() { privateRel002DialTrace = old }()
			var rows []string
			privateRel002DialTrace = newRel002DialTracer(time.Now, func(s string) { rows = append(rows, s) })
			privateRel002DialTrace.setDeadline(time.Now().Add(time.Minute))
			v, err := NewVless(VlessOption{Name: "sgp-1-reality", Server: "fixture.invalid", Port: 8443, UUID: "00000000-0000-0000-0000-000000000001"})
			if err != nil {
				t.Fatal(err)
			}
			left, right := net.Pipe()
			defer right.Close()
			v.dialer = traceDialer{conn: left}
			m := traceMetadata()
			c, err := v.DialContext(context.Background(), m)
			if err != nil {
				t.Fatal(err)
			}
			defer c.Close()
			_ = c.SetDeadline(time.Now().Add(2 * time.Second))
			if !N.NeedHandshake(c) {
				t.Fatal("early VLESS handshake hidden")
			}
			if len(rows) != 2 {
				t.Fatal(rows)
			} // setup success cannot mean VLESS response success
			m.Host = "private-canary"
			m.DstPort = 80 // observer must keep a minimal value snapshot
			peer := make(chan error, 1)
			go func() {
				// Fixed VLESS fields (22), length-prefixed domain and 4 payload bytes.
				header := make([]byte, 22+1+len("www.cloudflare.com")+4)
				_, e := io.ReadFull(right, header)
				if e == nil && string(header[len(header)-4:]) != "ping" {
					e = io.ErrUnexpectedEOF
				}
				if e == nil {
					_, e = right.Write([]byte{1, 0})
				} // bad VLESS response version
				peer <- e
			}()
			if buffered {
				b := buf.As([]byte("ping"))
				err = c.WriteBuffer(b)
			} else {
				var n int
				n, err = c.Write([]byte("ping"))
				if n != 4 {
					t.Fatal(n)
				}
			}
			if err != nil {
				t.Fatal(err)
			}
			if buffered {
				b := buf.New()
				defer b.Release()
				err = c.ReadBuffer(b)
			} else {
				_, err = c.Read(make([]byte, 8))
			}
			if err == nil || err.Error() != "unexpected response version" {
				t.Fatal(err)
			}
			if err = <-peer; err != nil {
				t.Fatal(err)
			}
			want := "[VERSTRO_REL002_STAGE v1] sgp-1-reality first_write entered\n[VERSTRO_REL002_STAGE v1] sgp-1-reality first_write returned\n[VERSTRO_REL002_STAGE v1] sgp-1-reality first_read entered\n[VERSTRO_REL002_STAGE v1] sgp-1-reality first_read error"
			if len(rows) != 6 || strings.Join(rows[2:], "\n") != want {
				t.Fatalf("missing first I/O evidence: %v", rows)
			}
		})
	}
}

func TestRel002IOIsOptInScopedAndKeepsOriginalConnection(t *testing.T) {
	s := newRel002DialTracer(time.Now, func(string) { t.Fatal("unexpected emission") })
	c := &traceConn{}
	if s.observeConn(c, traceMetadata(), "sgp-1-reality", "") != c {
		t.Fatal("default path wrapped")
	}
	s.setDeadline(time.Now().Add(time.Minute))
	for _, m := range []*C.Metadata{nil, {NetWork: C.UDP, Host: "www.cloudflare.com", DstPort: 443}, {NetWork: C.TCP, Host: "private-canary", DstPort: 443}} {
		if s.observeConn(c, m, "sgp-1-reality", "") != c {
			t.Fatal("unscoped path wrapped")
		}
	}
	for _, route := range []string{"unknown", "GLOBAL", "sgp-1-ss"} {
		if s.observeConn(c, traceMetadata(), route, "") != c {
			t.Fatal("unscoped route wrapped")
		}
	}
	for _, network := range []string{"ws", "grpc", "xhttp"} {
		if s.observeConn(c, traceMetadata(), "sgp-1-reality", network) != c {
			t.Fatal("unscoped transport wrapped")
		}
	}
	s.setDeadline(time.Time{})
	if s.observeConn(c, traceMetadata(), "sgp-1-reality", "") != c {
		t.Fatal("closed path wrapped")
	}
}

func TestRel002IOKeepsHandshakeErrorsAndEmitsOnlyOncePerDirection(t *testing.T) {
	var rows []string
	s := newRel002DialTracer(time.Now, func(row string) { rows = append(rows, row) })
	s.setDeadline(time.Now().Add(time.Minute))
	raw := &traceConn{}
	c := N.NewExtendedConn(s.observeConn(raw, traceMetadata(), "sgp-1-reality", "tcp"))
	if _, err := c.Write([]byte("private-payload")); err != nil {
		t.Fatal(err)
	}
	if _, err := c.Write([]byte("another-payload")); err != nil {
		t.Fatal(err)
	}
	for i := 0; i < 2; i++ {
		if _, err := c.Read(make([]byte, 1)); err == nil || err.Error() != "private-credential-canary" {
			t.Fatal(err)
		}
	}
	if len(rows) != 4 || strings.Contains(strings.Join(rows, ""), "payload") || strings.Contains(strings.Join(rows, ""), "canary") {
		t.Fatal(rows)
	}
	if rows[3] != "[VERSTRO_REL002_STAGE v1] sgp-1-reality first_read timeout" {
		t.Fatal(rows)
	}
}

// An actual trusted inner TLS/HTTP exchange through real VLESS framing. This is
// local loopback/pipe evidence only, not Reality or a production route test.
func TestRel002VlessFirstIOPreservesTrustedInnerTLSHTTP(t *testing.T) {
	target := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { io.WriteString(w, "local-trace-body") }))
	defer target.Close()
	roots := x509.NewCertPool()
	roots.AddCert(target.Certificate())
	old := privateRel002DialTrace
	defer func() { privateRel002DialTrace = old }()
	var rows []string
	privateRel002DialTrace = newRel002DialTracer(time.Now, func(row string) { rows = append(rows, row) })
	privateRel002DialTrace.setDeadline(time.Now().Add(time.Minute))
	left, right := net.Pipe()
	defer right.Close()
	v, err := NewVless(VlessOption{Name: "sgp-1-reality", Server: "fixture.invalid", Port: 8443, UUID: "00000000-0000-0000-0000-000000000001"})
	if err != nil {
		t.Fatal(err)
	}
	v.dialer = traceDialer{conn: left}
	c, err := v.DialContext(context.Background(), traceMetadata())
	if err != nil {
		t.Fatal(err)
	}
	defer c.Close()
	_ = c.SetDeadline(time.Now().Add(3 * time.Second))
	peer := make(chan error, 1)
	go func() {
		defer right.Close()
		header := make([]byte, 23+len("www.cloudflare.com"))
		if _, e := io.ReadFull(right, header); e != nil {
			peer <- e
			return
		}
		remote, e := net.DialTimeout("tcp", target.Listener.Addr().String(), time.Second)
		if e != nil {
			peer <- e
			return
		}
		defer remote.Close()
		_ = remote.SetDeadline(time.Now().Add(3 * time.Second))
		copied := make(chan struct{})
		go func() { _, _ = io.Copy(remote, right); close(copied) }()
		if _, e = right.Write([]byte{0, 0}); e == nil {
			_, e = io.Copy(right, remote)
		}
		right.Close()
		<-copied
		peer <- e
	}()
	inner := tls.Client(c, &tls.Config{RootCAs: roots, ServerName: "example.com", MinVersion: tls.VersionTLS12})
	if err = inner.Handshake(); err != nil {
		t.Fatal(err)
	}
	if !inner.ConnectionState().HandshakeComplete {
		t.Fatal("inner TLS incomplete")
	}
	if _, err = io.WriteString(inner, "GET / HTTP/1.1\r\nHost: example.com\r\nConnection: close\r\n\r\n"); err != nil {
		t.Fatal(err)
	}
	body, err := io.ReadAll(inner)
	if err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(string(body), "local-trace-body") {
		t.Fatal("HTTP body lost")
	}
	if err = <-peer; err != nil {
		t.Fatal(err)
	}
	if len(rows) != 6 || !slices.Contains(rows[2:], "[VERSTRO_REL002_STAGE v1] sgp-1-reality first_write returned") || !slices.Contains(rows[2:], "[VERSTRO_REL002_STAGE v1] sgp-1-reality first_read returned") {
		t.Fatal(rows)
	}
}

func TestRel002IOCannotBypassObservationOrEmitAfterClose(t *testing.T) {
	var rows []string
	s := newRel002DialTracer(time.Now, func(row string) { rows = append(rows, row) })
	s.setDeadline(time.Now().Add(time.Minute))
	raw := &traceConn{}
	c := s.observeConn(raw, traceMetadata(), "sgp-1-reality", "")
	if N.UnwrapReader(c) != c || N.UnwrapWriter(c) != c {
		t.Fatal("copy bypasses first I/O observer")
	}
	s.setDeadline(time.Time{})
	if n, err := c.Write([]byte("unchanged")); n != 9 || err != nil {
		t.Fatal(n, err)
	}
	if _, err := c.Read(make([]byte, 1)); err == nil {
		t.Fatal("underlying error suppressed")
	}
	if len(rows) != 0 {
		t.Fatal("closed scope emitted", rows)
	}
}

func TestRel002IOConcurrentDirectionsKeepSixteenRecordBudget(t *testing.T) {
	var rows []string
	s := newRel002DialTracer(time.Now, func(row string) { rows = append(rows, row) })
	s.setDeadline(time.Now().Add(time.Minute))
	var wg sync.WaitGroup
	for i := 0; i < 32; i++ {
		c := s.observeConn(&traceConn{}, traceMetadata(), "sgp-1-reality", "")
		for j := 0; j < 2; j++ {
			wg.Add(2)
			go func() { defer wg.Done(); c.Write([]byte("canary")) }()
			go func() { defer wg.Done(); c.Read(make([]byte, 1)) }()
		}
	}
	wg.Wait()
	if len(rows) != 16 {
		t.Fatal("record budget", len(rows))
	}
}

func TestRel002VlessFirstIOSurvivesRealRelayFastCopy(t *testing.T) {
	old := privateRel002DialTrace
	defer func() { privateRel002DialTrace = old }()
	var rows []string
	privateRel002DialTrace = newRel002DialTracer(time.Now, func(row string) { rows = append(rows, row) })
	privateRel002DialTrace.setDeadline(time.Now().Add(time.Minute))
	left, right := net.Pipe()
	defer right.Close()
	v, err := NewVless(VlessOption{Name: "sgp-1-reality", Server: "fixture.invalid", Port: 8443, UUID: "00000000-0000-0000-0000-000000000001"})
	if err != nil {
		t.Fatal(err)
	}
	v.dialer = traceDialer{conn: left}
	c, err := v.DialContext(context.Background(), traceMetadata())
	if err != nil {
		t.Fatal(err)
	}
	app, inbound := net.Pipe()
	defer app.Close()
	for _, conn := range []net.Conn{app, inbound, right, c} {
		_ = conn.SetDeadline(time.Now().Add(3 * time.Second))
	}
	peer := make(chan error, 1)
	go func() {
		defer right.Close()
		data := make([]byte, 27+len("www.cloudflare.com"))
		_, e := io.ReadFull(right, data)
		if e == nil && string(data[len(data)-4:]) != "ping" {
			e = io.ErrUnexpectedEOF
		}
		if e == nil {
			_, e = right.Write([]byte{0, 0, 'p', 'o', 'n', 'g'})
		}
		peer <- e
	}()
	relayed := make(chan struct{})
	go func() { N.Relay(inbound, c); close(relayed) }()
	if _, err = app.Write([]byte("ping")); err != nil {
		t.Fatal(err)
	}
	response := make([]byte, 4)
	if _, err = io.ReadFull(app, response); err != nil || string(response) != "pong" {
		t.Fatal(string(response), err)
	}
	app.Close()
	select {
	case <-relayed:
	case <-time.After(4 * time.Second):
		t.Fatal("relay did not close")
	}
	if err = <-peer; err != nil {
		t.Fatal(err)
	}
	if len(rows) != 6 || !slices.Contains(rows[2:], "[VERSTRO_REL002_STAGE v1] sgp-1-reality first_write returned") || !slices.Contains(rows[2:], "[VERSTRO_REL002_STAGE v1] sgp-1-reality first_read returned") {
		t.Fatal(rows)
	}
}

func TestRel002ZeroLengthDoesNotClaimDataAndExpiredScopeKeepsIO(t *testing.T) {
	now := time.Now()
	var rows []string
	s := newRel002DialTracer(func() time.Time { return now }, func(row string) { rows = append(rows, row) })
	s.setDeadline(now.Add(time.Minute))
	raw := &traceConn{}
	c := s.observeConn(raw, traceMetadata(), "sgp-1-reality", "")
	if n, err := c.Write(nil); n != 0 || err != nil {
		t.Fatal(n, err)
	}
	if len(rows) != 0 {
		t.Fatal("empty call claimed data", rows)
	}
	now = now.Add(time.Minute)
	if n, err := c.Write([]byte("payload")); n != 7 || err != nil {
		t.Fatal(n, err)
	}
	if _, err := c.Read(make([]byte, 1)); err == nil {
		t.Fatal("error changed")
	}
	if len(rows) != 0 {
		t.Fatal("expired scope emitted", rows)
	}
	if s.observeConn(raw, traceMetadata(), "sgp-1-reality", "") != raw {
		t.Fatal("expired scope wrapped")
	}
	if err := c.Close(); err != nil || !raw.closed {
		t.Fatal("close changed", err)
	}
}

type traceBlockingConn struct {
	traceConn
	entered, release chan struct{}
}

func (c *traceBlockingConn) Read([]byte) (int, error) {
	close(c.entered)
	<-c.release
	return 0, io.EOF
}
func TestRel002BlockedFirstReadIsVisibleBeforeItReturns(t *testing.T) {
	var rows []string
	s := newRel002DialTracer(time.Now, func(row string) { rows = append(rows, row) })
	s.setDeadline(time.Now().Add(time.Minute))
	raw := &traceBlockingConn{entered: make(chan struct{}), release: make(chan struct{})}
	c := s.observeConn(raw, traceMetadata(), "sgp-1-reality", "")
	done := make(chan error, 1)
	go func() { _, err := c.Read(make([]byte, 1)); done <- err }()
	<-raw.entered
	s.mu.Lock()
	before := append([]string(nil), rows...)
	s.mu.Unlock()
	close(raw.release)
	if err := <-done; err != io.EOF {
		t.Fatal(err)
	}
	if len(before) != 1 || before[0] != "[VERSTRO_REL002_STAGE v1] sgp-1-reality first_read entered" {
		t.Fatal("blocked read invisible", before)
	}
	if len(rows) != 2 || rows[1] != "[VERSTRO_REL002_STAGE v1] sgp-1-reality first_read eof" {
		t.Fatal(rows)
	}
}
