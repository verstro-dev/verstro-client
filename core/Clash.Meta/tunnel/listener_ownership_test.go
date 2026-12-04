//go:build verstro_listener_qa

package tunnel

import (
	"bufio"
	"context"
	"fmt"
	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/component/listenerownership"
	P "github.com/metacubex/mihomo/component/process"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/listener/mixed"
	R "github.com/metacubex/mihomo/rules/common"
	"io"
	"net"
	"net/netip"
	"strings"
	"sync/atomic"
	"testing"
	"time"
)

func TestListenerOwnershipRealMixedThroughActualTunnelAndHop(t *testing.T) {
	for _, kind := range []string{"ok", "dial-failure", "multi-hop", "foreign-nonce", "config-change", "replay", "duplicate-header", "stream-failure", "context-failure"} {
		t.Run(kind, func(t *testing.T) {
			probeFixture(t)
			oldStatus, oldSniff, oldProcess := Status(), sniffingEnable, FindProcessMode()
			oldAllowed := inbound.AllowedIPs()
			OnRunning()
			sniffingEnable = false
			SetFindProcessMode(P.FindProcessOff)
			inbound.SetAllowedIPs([]netip.Prefix{netip.MustParsePrefix("127.0.0.0/8")})
			defer func() {
				status.Store(oldStatus)
				sniffingEnable = oldSniff
				SetFindProcessMode(oldProcess)
				inbound.SetAllowedIPs(oldAllowed)
			}()
			rules = []C.Rule{R.NewDomain("dl.verstro.com", "node")}
			var dials atomic.Int32
			leaf := proxies["node"].(*probeLeaf)
			leaf.dial = func(ctx context.Context, _ *C.Metadata) (C.Conn, error) {
				dials.Add(1)
				if kind == "dial-failure" {
					return nil, context.Canceled
				}
				a, b := net.Pipe()
				go func() { defer b.Close(); io.Copy(b, b) }()
				conn := probeConnFor(a, leaf).(*probeConn)
				if kind == "context-failure" {
					<-ctx.Done()
				}
				if kind == "stream-failure" {
					return &failedListenerSetupConn{Conn: conn}, nil
				}
				if kind == "multi-hop" {
					conn.hops = append(conn.hops, C.ProbeHop{ID: "extra", Type: C.Vless})
				}
				return conn, nil
			}
			l, e := mixed.New("127.0.0.1:0", Tunnel)
			if e != nil {
				t.Fatal(e)
			}
			defer l.Close()
			before := l.OwnershipSnapshot()
			nonce := strings.Repeat("b", 32)
			instance := before.Instance
			if kind == "foreign-nonce" {
				instance = strings.Repeat("c", 32)
			}
			c, e := net.DialTimeout("tcp", l.Address(), time.Second)
			if e != nil {
				t.Fatal(e)
			}
			defer c.Close()
			c.SetDeadline(time.Now().Add(3 * time.Second))
			if kind == "context-failure" {
				c.SetDeadline(time.Now().Add(20 * time.Second))
			}
			extra := ""
			if kind == "duplicate-header" {
				extra = fmt.Sprintf("%s: %s:%s\r\n", listenerownership.Header, instance, nonce)
			}
			fmt.Fprintf(c, "CONNECT dl.verstro.com:443 HTTP/1.1\r\nHost: dl.verstro.com:443\r\n%s: %s:%s\r\n%s\r\n", listenerownership.Header, instance, nonce, extra)
			reader := bufio.NewReader(c)
			line, _ := reader.ReadString('\n')
			if !strings.Contains(line, "200") {
				t.Fatal("CONNECT")
			}
			for {
				v, e := reader.ReadString('\n')
				if e != nil {
					t.Fatal(e)
				}
				if v == "\r\n" {
					break
				}
			}
			if kind == "stream-failure" {
				fmt.Fprint(c, "qa-local")
			}
			if kind == "dial-failure" || kind == "duplicate-header" || kind == "stream-failure" || kind == "context-failure" {
				io.ReadAll(reader)
			} else {
				fmt.Fprint(c, "qa-local")
				body := make([]byte, 8)
				if _, e := io.ReadFull(reader, body); e != nil || string(body) != "qa-local" {
					t.Fatal("actual tunnel relay")
				}
			}
			if kind == "config-change" {
				SetMode(Direct)
			}
			c.Close()
			deadline := time.Now().Add(2 * time.Second)
			for {
				phase := l.OwnershipSnapshot().Phase
				if phase != "accepted" && phase != "entered" && phase != "hopped" || time.Now().After(deadline) {
					break
				}
				time.Sleep(time.Millisecond)
			}
			got := l.OwnershipSnapshot()
			if kind == "replay" {
				second, e := net.DialTimeout("tcp", l.Address(), time.Second)
				if e != nil {
					t.Fatal(e)
				}
				defer second.Close()
				second.SetDeadline(time.Now().Add(time.Second))
				fmt.Fprintf(second, "CONNECT dl.verstro.com:443 HTTP/1.1\r\nHost: dl.verstro.com:443\r\n%s: %s:%s\r\n\r\n", listenerownership.Header, instance, nonce)
				r := bufio.NewReader(second)
				for {
					line, e := r.ReadString('\n')
					if e != nil {
						t.Fatal(e)
					}
					if line == "\r\n" {
						break
					}
				}
				second.Write([]byte("must-not-dial"))
				io.ReadAll(r)
				second.Close()
				if dials.Load() != 1 {
					t.Fatalf("replay performed another dial: %d", dials.Load())
				}
				if l.OwnershipSnapshot().Phase != "ambiguous" {
					t.Fatal("replay revived receipt")
				}
				return
			}
			if kind == "ok" {
				if got.Phase != "complete" || got.HopHash != listenerownership.Hash(leaf.id) || got.RequestHash != listenerownership.Hash(nonce) || got.Dials != 1 {
					t.Fatalf("%+v", got)
				}
			} else if got.Phase == "complete" {
				t.Fatalf("false ownership %+v", got)
			}
			if kind == "duplicate-header" && dials.Load() != 0 {
				t.Fatalf("duplicate header dialed %d", dials.Load())
			}
			if kind == "dial-failure" && (!got.Finished || got.FailureStage != "dial" || got.FailureKind != "cancelled" || got.HopHash != "") {
				t.Fatalf("failed dial audit: %+v", got)
			}
			if kind == "stream-failure" || kind == "context-failure" {
				stage, want := "stream_setup", "eof"
				if kind == "context-failure" {
					stage, want = "context", "timeout"
				}
				if !got.Finished || got.FailureStage != stage || got.FailureKind != want || got.HopHash != "" || dials.Load() != 1 {
					t.Fatalf("failure boundary: %+v dials=%d", got, dials.Load())
				}
			}
			if kind == "dial-failure" && dials.Load() != 1 {
				t.Fatalf("tagged connection retried %d", dials.Load())
			}
		})
	}
}

type failedListenerSetupConn struct{ C.Conn }

func (c *failedListenerSetupConn) NeedHandshake() bool       { return true }
func (c *failedListenerSetupConn) Write([]byte) (int, error) { return 0, io.ErrUnexpectedEOF }

// Typed wrapper negatives supplement the real outbound/Selector producer test.
func TestListenerPhysicalHopRejectsAmbiguityAndPreservesMacGate(t *testing.T) {
	physical := C.ProbeHop{ID: "leaf", Type: C.Vless, IndependentTCP: true}
	selector := C.ProbeHop{ID: "group", Type: C.Selector}
	cases := [][]C.ProbeHop{
		nil, {selector, physical}, {physical, physical},
		{physical, {ID: "other", Type: C.Shadowsocks, IndependentTCP: true}},
		{physical, {ID: "unknown", Type: C.URLTest}},
		{{ID: "", Type: C.Vless, IndependentTCP: true}},
		{{ID: "leaf", Type: C.Vless}},
		{physical, selector, selector},
	}
	for i, hops := range cases {
		a, b := net.Pipe()
		c := probeConnFor(a, &probeLeaf{id: "unused", tp: C.Vless}).(*probeConn)
		c.hops = hops
		if _, ok := actualListenerProbeHop(c); ok {
			t.Fatalf("unsafe chain %d accepted", i)
		}
		c.Close()
		b.Close()
	}
	a, b := net.Pipe()
	defer a.Close()
	defer b.Close()
	c := probeConnFor(a, &probeLeaf{id: "leaf", tp: C.Vless}).(*probeConn)
	c.hops = []C.ProbeHop{physical, selector}
	if _, ok := actualListenerProbeHop(c); !ok {
		t.Fatal("typed selector rejected")
	}
	if _, ok := actualProbeHop(c); ok {
		t.Fatal("macOS strict gate changed")
	}
	cyc := &listenerCycleConn{Conn: c}
	cyc.next = cyc
	if _, ok := actualListenerProbeHop(cyc); ok {
		t.Fatal("unbounded wrapper accepted")
	}
}

type listenerCycleConn struct {
	C.Conn
	next any
}

func (c *listenerCycleConn) Upstream() any { return c.next }
