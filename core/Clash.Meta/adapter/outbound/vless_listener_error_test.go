//go:build verstro_listener_qa

package outbound

import (
	"context"
	"errors"
	"fmt"
	"io"
	"net"
	"net/netip"
	"strings"
	"sync/atomic"
	"syscall"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/listenerownership"
	"github.com/metacubex/mihomo/component/loopback"
	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
)

// No resolver or socket is used: both actual VLESS TCP error exits consume this
// injected dialer, including the real TLS stream-setup path.
type listenerErrorDialer struct {
	cause  error
	stream bool
	calls  atomic.Int32
	conn   *listenerErrorConn
}

func (d *listenerErrorDialer) DialContext(context.Context, string, string) (net.Conn, error) {
	d.calls.Add(1)
	if !d.stream {
		return nil, d.cause
	}
	d.conn = &listenerErrorConn{cause: d.cause}
	return d.conn, nil
}
func (*listenerErrorDialer) ListenPacket(context.Context, string, string, netip.AddrPort) (net.PacketConn, error) {
	panic("packet IO forbidden")
}

type listenerErrorConn struct {
	cause  error
	closes atomic.Int32
}

func (c *listenerErrorConn) Read([]byte) (int, error)  { return 0, c.cause }
func (c *listenerErrorConn) Write([]byte) (int, error) { return 0, c.cause }
func (c *listenerErrorConn) Close() error              { c.closes.Add(1); return nil }
func (*listenerErrorConn) LocalAddr() net.Addr {
	return &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 1}
}
func (*listenerErrorConn) RemoteAddr() net.Addr {
	return &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 2}
}
func (*listenerErrorConn) SetDeadline(time.Time) error      { return nil }
func (*listenerErrorConn) SetReadDeadline(time.Time) error  { return nil }
func (*listenerErrorConn) SetWriteDeadline(time.Time) error { return nil }

func TestVlessTCPErrorRecordsScopedTypedFailure(t *testing.T) {
	for _, row := range []struct {
		name  string
		cause error
		kind  string
	}{
		{"cancelled", context.Canceled, "cancelled"}, {"deadline", context.DeadlineExceeded, "timeout"},
		{"dns", &net.DNSError{Err: "fixture-private", Name: "fixture-private"}, "dns"},
		{"refused", syscall.ECONNREFUSED, "refused"}, {"unreachable", syscall.ENETUNREACH, "unreachable"},
		{"reset", syscall.ECONNRESET, "reset"}, {"eof", io.EOF, "eof"}, {"other", errors.New("fixture-private"), "other"},
		{"ip-not-found", resolver.ErrIPNotFound, "other"}, {"ip-version", resolver.ErrIPVersion, "other"},
		{"ipv6-disabled", resolver.ErrIPv6Disabled, "other"}, {"reject", loopback.ErrReject, "other"},
	} {
		for _, stream := range []bool{false, true} {
			for _, scoped := range []bool{false, true} {
				t.Run(fmt.Sprintf("%s/stream=%t/scoped=%t", row.name, stream, scoped), func(t *testing.T) {
					owner := listenerownership.New(&net.TCPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 17890})
					if owner == nil {
						t.Fatal("private listener QA disabled")
					}
					defer owner.Close()
					receipt := owner.Accept(owner.Snapshot().Instance+":"+strings.Repeat("b", 32), listenerownership.Target, &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 1})
					if receipt == nil || !receipt.Enter() || !receipt.AllowDial() {
						t.Fatal("receipt not bound")
					}
					metadata := &C.Metadata{NetWork: C.TCP, Host: "fixture.invalid", DstPort: 443}
					if scoped {
						metadata.ListenerOwnership = receipt
					}
					dial := &listenerErrorDialer{cause: row.cause, stream: stream}
					v, err := NewVless(VlessOption{BasicOption: BasicOption{DialerForAPI: dial}, Name: "fixture", Server: "fixture.invalid", Port: 443, UUID: "00000000-0000-0000-0000-000000000000", TLS: stream})
					if err != nil {
						t.Fatal(err)
					}
					conn, err := v.DialContext(context.Background(), metadata)
					if conn != nil || err == nil || dial.calls.Load() != 1 {
						t.Fatalf("unexpected dial result: conn=%v err=%v calls=%d", conn, err, dial.calls.Load())
					}
					if stream && (dial.conn == nil || dial.conn.closes.Load() == 0) {
						t.Fatal("failed stream was not closed")
					}
					if err.Error() != fmt.Sprintf("%s connect error: %s", v.addr, row.cause.Error()) {
						t.Fatalf("error display changed: %v", err)
					}
					if errors.Is(err, row.cause) {
						t.Error("returned error chain changed")
					}
					receipt.Fail("dial", err)
					receipt.Finish()
					got := owner.Snapshot()
					want := "other"
					if scoped {
						want = row.kind
					}
					wantStage := "dial"
					if scoped && stream {
						wantStage = "stream_setup"
					}
					if got.FailureKind != want || got.FailureStage != wantStage || !got.Finished || got.HopHash != "" {
						t.Errorf("classification lost: %+v want=%s", got, want)
					}
					if strings.Contains(fmt.Sprintf("%+v", got), "fixture-private") {
						t.Fatal("raw error exported")
					}
				})
			}
		}
	}
}
