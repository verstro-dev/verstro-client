//go:build verstro_listener_qa

package tunnel_test

import (
	"bufio"
	"context"
	"fmt"
	"io"
	"net"
	"net/netip"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/adapter/outbound"
	G "github.com/metacubex/mihomo/adapter/outboundgroup"
	P "github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/component/listenerownership"
	Process "github.com/metacubex/mihomo/component/process"
	C "github.com/metacubex/mihomo/constant"
	CP "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/listener/mixed"
	T "github.com/metacubex/mihomo/tunnel"
)

type actualChainLeaf struct {
	*outbound.Base
	dials       atomic.Int32
	extra       bool
	exclusive   bool
	dialerProxy string
	nested      bool
	smux        bool
}

func (p *actualChainLeaf) OwnedProbeExclusive() bool { return p.exclusive }
func (p *actualChainLeaf) ProxyInfo() C.ProxyInfo {
	info := p.Base.ProxyInfo()
	info.DialerProxy = p.dialerProxy
	info.SMUX = p.smux
	return info
}
func (p *actualChainLeaf) DialContext(context.Context, *C.Metadata) (C.Conn, error) {
	p.dials.Add(1)
	a, b := net.Pipe()
	go func() { defer b.Close(); io.Copy(b, b) }()
	var transport net.Conn = a
	if p.nested {
		transport = outbound.NewConn(transport, outbound.NewBase(outbound.BaseOption{Name: "inner", Type: C.Vless}))
	}
	c := outbound.NewConn(transport, p)
	if p.extra {
		c.AppendToChains(outbound.NewBase(outbound.BaseOption{Name: "second", Type: C.Shadowsocks}))
	}
	return c, nil
}
func actualSelector(t *testing.T, name string, child C.Proxy) C.Proxy {
	t.Helper()
	hc := P.NewHealthCheck([]C.Proxy{child}, "", 0, 0, true, nil)
	pd, e := P.NewCompatibleProvider(name+"-fixture", []C.Proxy{child}, hc)
	if e != nil {
		t.Fatal(e)
	}
	t.Cleanup(func() { pd.Close() })
	selector, e := G.NewSelector(G.GroupCommonOption{Name: name}, G.SelectorOption{}, child, []CP.ProxyProvider{pd})
	if e != nil {
		t.Fatal(e)
	}
	return adapter.NewProxy(selector)
}
func TestRealNewConnThroughPrimaryAndGlobalSelector(t *testing.T) {
	for _, kind := range []string{"ok", "multi-transport", "nested-transport", "nonexclusive", "dialer-proxy", "smux"} {
		t.Run(kind, func(t *testing.T) {
			oldProxies, oldProviders, oldMode := T.Proxies(), T.Providers(), T.Mode()
			oldStatus, oldProcess := T.Status(), T.FindProcessMode()
			oldAllowed := inbound.AllowedIPs()
			T.OnRunning()
			T.SetFindProcessMode(Process.FindProcessOff)
			inbound.SetAllowedIPs([]netip.Prefix{netip.MustParsePrefix("127.0.0.0/8")})
			defer func() {
				T.UpdateProxies(oldProxies, oldProviders)
				T.SetMode(oldMode)
				switch oldStatus {
				case T.Suspend:
					T.OnSuspend()
				case T.Inner:
					T.OnInnerLoading()
				case T.Running:
					T.OnRunning()
				}
				T.SetFindProcessMode(oldProcess)
				inbound.SetAllowedIPs(oldAllowed)
			}()
			leaf := &actualChainLeaf{Base: outbound.NewBase(outbound.BaseOption{Name: "node", Type: C.Vless}), exclusive: true}
			switch kind {
			case "multi-transport":
				leaf.extra = true
			case "nested-transport":
				leaf.nested = true
			case "nonexclusive":
				leaf.exclusive = false
			case "dialer-proxy":
				leaf.dialerProxy = "fixture-private"
			case "smux":
				leaf.smux = true
			}
			node := adapter.NewProxy(leaf)
			primary := actualSelector(t, "primary", node)
			global := actualSelector(t, "GLOBAL", primary)
			T.UpdateProxies(map[string]C.Proxy{"node": node, "primary": primary, "GLOBAL": global}, nil)
			T.SetMode(T.Global)
			// Directly exercise the actual connection producer and real selector wrappers.
			c, e := global.DialContext(context.Background(), &C.Metadata{NetWork: C.TCP, Host: "dl.verstro.com", DstPort: 443})
			if e != nil {
				t.Fatal(e)
			}
			hops := c.(interface{ ProbeHops() []C.ProbeHop }).ProbeHops()
			if len(hops) != 3 && kind != "multi-transport" {
				t.Fatalf("expected actual leaf+2 selectors: %+v", hops)
			}
			c.Close()
			l, e := mixed.New("127.0.0.1:0", T.Tunnel)
			if e != nil {
				t.Fatal(e)
			}
			defer l.Close()
			before := l.OwnershipSnapshot()
			nonce := strings.Repeat("b", 32)
			user, e := net.DialTimeout("tcp", l.Address(), time.Second)
			if e != nil {
				t.Fatal(e)
			}
			defer user.Close()
			user.SetDeadline(time.Now().Add(3 * time.Second))
			fmt.Fprintf(user, "CONNECT dl.verstro.com:443 HTTP/1.1\r\nHost: dl.verstro.com:443\r\n%s: %s:%s\r\n\r\n", listenerownership.Header, before.Instance, nonce)
			reader := bufio.NewReader(user)
			for {
				line, e := reader.ReadString('\n')
				if e != nil {
					t.Fatal(e)
				}
				if line == "\r\n" {
					break
				}
			}
			fmt.Fprint(user, "qa-local")
			body := make([]byte, 8)
			if _, e = io.ReadFull(reader, body); e != nil || string(body) != "qa-local" {
				t.Fatal("actual local relay", e)
			}
			user.Close()
			until := time.Now().Add(time.Second)
			for !l.OwnershipSnapshot().Finished && time.Now().Before(until) {
				time.Sleep(time.Millisecond)
			}
			got := l.OwnershipSnapshot()
			if kind == "ok" {
				if got.Phase != "complete" || got.HopHash != listenerownership.Hash(leaf.Id()) || !got.Finished {
					t.Fatalf("real selector chain rejected: %+v", got)
				}
			} else if got.Phase == "complete" || got.HopHash != "" {
				t.Fatalf("unsafe physical chain accepted: %+v", got)
			}
			if leaf.dials.Load() != 2 {
				t.Fatalf("unexpected retry: %d", leaf.dials.Load())
			}
		})
	}
}

// A client FIN does not mean the upstream has finished its reverse direction.
// This uses actual loopback TCP and the real relay, without changing relay policy.
func TestListenerHalfCloseWaitsForUpstreamBeforeFinish(t *testing.T) {
	oldProxies, oldProviders, oldMode := T.Proxies(), T.Providers(), T.Mode()
	oldStatus, oldProcess := T.Status(), T.FindProcessMode()
	oldAllowed := inbound.AllowedIPs()
	T.OnRunning()
	T.SetFindProcessMode(Process.FindProcessOff)
	inbound.SetAllowedIPs([]netip.Prefix{netip.MustParsePrefix("127.0.0.0/8")})
	defer func() {
		T.UpdateProxies(oldProxies, oldProviders)
		T.SetMode(oldMode)
		T.SetFindProcessMode(oldProcess)
		inbound.SetAllowedIPs(oldAllowed)
		switch oldStatus {
		case T.Suspend:
			T.OnSuspend()
		case T.Inner:
			T.OnInnerLoading()
		case T.Running:
			T.OnRunning()
		}
	}()
	upstream, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer upstream.Close()
	release := make(chan struct{})
	var released atomic.Bool
	end := func() {
		if released.CompareAndSwap(false, true) {
			close(release)
		}
	}
	defer end()
	eof := make(chan error, 1)
	go func() {
		c, e := upstream.Accept()
		if e != nil {
			eof <- e
			return
		}
		defer c.Close()
		c.SetDeadline(time.Now().Add(4 * time.Second))
		raw, e := io.ReadAll(c)
		if e == nil && string(raw) != "local-half-close" {
			e = fmt.Errorf("unexpected local fixture body")
		}
		eof <- e
		<-release
	}()
	leaf := &halfCloseLeaf{Base: outbound.NewBase(outbound.BaseOption{Name: "node", Type: C.Vless}), address: upstream.Addr().String()}
	node := adapter.NewProxy(leaf)
	primary := actualSelector(t, "primary", node)
	global := actualSelector(t, "GLOBAL", primary)
	T.UpdateProxies(map[string]C.Proxy{"node": node, "primary": primary, "GLOBAL": global}, nil)
	T.SetMode(T.Global)
	l, err := mixed.New("127.0.0.1:0", T.Tunnel)
	if err != nil {
		t.Fatal(err)
	}
	defer l.Close()
	before := l.OwnershipSnapshot()
	user, err := net.DialTimeout("tcp", l.Address(), time.Second)
	if err != nil {
		t.Fatal(err)
	}
	defer user.Close()
	user.SetDeadline(time.Now().Add(4 * time.Second))
	fmt.Fprintf(user, "CONNECT dl.verstro.com:443 HTTP/1.1\r\nHost: dl.verstro.com:443\r\n%s: %s:%s\r\n\r\n", listenerownership.Header, before.Instance, strings.Repeat("b", 32))
	reader := bufio.NewReader(user)
	for {
		line, e := reader.ReadString('\n')
		if e != nil {
			t.Fatal(e)
		}
		if line == "\r\n" {
			break
		}
	}
	fmt.Fprint(user, "local-half-close")
	if err = user.(*net.TCPConn).CloseWrite(); err != nil {
		t.Fatal(err)
	}
	select {
	case err = <-eof:
		if err != nil {
			t.Fatal(err)
		}
	case <-time.After(2 * time.Second):
		t.Fatal("upstream did not receive FIN")
	}
	held := l.OwnershipSnapshot()
	if held.Phase != "hopped" || held.Finished || held.HopHash != listenerownership.Hash(leaf.Id()) || held.Entries != 1 || held.Dials != 1 || held.FailureStage != "none" {
		t.Fatalf("half-close incorrectly finalized: %+v", held)
	}
	end()
	until := time.Now().Add(time.Second)
	for !l.OwnershipSnapshot().Finished && time.Now().Before(until) {
		time.Sleep(time.Millisecond)
	}
	done := l.OwnershipSnapshot()
	if done.Phase != "complete" || !done.Finished || done.FailureStage != "none" || leaf.dials.Load() != 1 {
		t.Fatalf("upstream finish not observed: %+v dials=%d", done, leaf.dials.Load())
	}
}

type halfCloseLeaf struct {
	*outbound.Base
	address string
	dials   atomic.Int32
}

func (p *halfCloseLeaf) OwnedProbeExclusive() bool { return true }
func (p *halfCloseLeaf) DialContext(ctx context.Context, _ *C.Metadata) (C.Conn, error) {
	p.dials.Add(1)
	c, e := (&net.Dialer{}).DialContext(ctx, "tcp", p.address)
	if e != nil {
		return nil, e
	}
	return outbound.NewConn(c, p), nil
}
