package tunnel

import (
	"context"
	N "github.com/metacubex/mihomo/common/net"
	"github.com/metacubex/mihomo/component/probegeneration"
	"net"
	"net/netip"
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"
	R "github.com/metacubex/mihomo/rules/common"
)

func probeFixture(t *testing.T) {
	t.Helper()
	probegeneration.InvalidateTun()
	oldRules, oldProxies, oldMode := rules, proxies, mode
	rules = []C.Rule{R.NewDomainSuffix("verstro.com", "DIRECT"), R.NewDomainSuffix("verstro.dev", "DIRECT"), R.NewDomainSuffix("verstro.io", "DIRECT")}
	proxies = map[string]C.Proxy{"node": &probeLeaf{id: "leaf-1", tp: C.Vless}}
	mode = Rule
	t.Cleanup(func() { EndOwnedProbe(""); rules = oldRules; proxies = oldProxies; mode = oldMode })
}
func probeMetadata() *C.Metadata {
	return &C.Metadata{ProbeGeneration: probegeneration.TunCurrent(), NetWork: C.TCP, Type: C.TUN, Host: "connectivity.verstro.com", RawSrcAddr: &net.TCPAddr{IP: net.ParseIP("192.0.2.2"), Port: 41001}, RawDstAddr: &net.TCPAddr{IP: net.ParseIP("198.18.0.9"), Port: 443}}
}
func TestOwnedProbeRuleOwnership(t *testing.T) {
	probeFixture(t)
	before := append([]C.Rule(nil), rules...)
	if !BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("begin")
	}
	if len(rules) != 4 || rules[0].Payload() != "connectivity.verstro.com" {
		t.Fatal("not exact first rule")
	}
	if BeginOwnedProbe("other", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("overlap")
	}
	EndOwnedProbe("other")
	if len(rules) != 4 {
		t.Fatal("foreign release")
	}
	EndOwnedProbe("round")
	for i := range before {
		if rules[i] != before[i] {
			t.Fatal("user rules changed")
		}
	}
}
func TestOwnedProbePreflightRejects(t *testing.T) {
	for _, kind := range []string{"direct", "global", "conflict", "prefix", "unsupported"} {
		t.Run(kind, func(t *testing.T) {
			probeFixture(t)
			switch kind {
			case "direct":
				mode = Direct
			case "global":
				mode = Global
			case "conflict":
				rules = append(rules, R.NewDomain("connectivity.verstro.com", "node"))
			case "prefix":
				rules = append([]C.Rule{R.NewDomain("user.test", "DIRECT")}, rules...)
			case "unsupported":
				proxies["node"] = &probeLeaf{id: "leaf-1", tp: C.Direct}
			}
			if BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second) {
				t.Fatal("unsafe preflight")
			}
		})
	}
}
func TestOwnedProbeRawTupleReceipt(t *testing.T) {
	probeFixture(t)
	if !BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("begin")
	}
	m := probeMetadata()
	mark := captureOwnedProbe(m)
	m.RawDstAddr = &net.TCPAddr{IP: net.ParseIP("203.0.113.9"), Port: 443} // 模拟目标改写，原始键不变。
	if !BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443") {
		t.Fatal("bind")
	}
	a, b := net.Pipe()
	defer b.Close()
	remote := probeConnFor(a, proxies["node"].Adapter())
	defer remote.Close()
	leave := recordOwnedProbe(mark, ownedProbe.rule, remote)
	defer leave()
	if ReadOwnedProbe("round") != "matched" {
		t.Fatal("missing actual source")
	}
	leave()
	if ReadOwnedProbe("round") != "matched" {
		t.Fatal("own receipt lost on EOF")
	}
	EndOwnedProbe("round")
	if ReadOwnedProbe("round") != "unknown" {
		t.Fatal("stale")
	}
}
func TestOwnedProbeLateBindAndDuplicate(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	mark := captureOwnedProbe(probeMetadata())
	a, b := net.Pipe()
	defer b.Close()
	c := probeConnFor(a, proxies["node"].Adapter())
	defer c.Close()
	leave := recordOwnedProbe(mark, ownedProbe.rule, c)
	defer leave()
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	if ReadOwnedProbe("round") != "matched" {
		t.Fatal("late bind")
	}
	leave2 := recordOwnedProbe(mark, ownedProbe.rule, c)
	defer leave2()
	if ReadOwnedProbe("round") != "unknown" {
		t.Fatal("duplicate accepted")
	}
}
func TestOwnedProbeTypedIdentityAndInbound(t *testing.T) {
	for _, kind := range []string{"direct", "same-name-new-instance", "http", "old-lease"} {
		t.Run(kind, func(t *testing.T) {
			probeFixture(t)
			BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
			m := probeMetadata()
			if kind == "http" {
				m.Type = C.HTTP
			}
			mark := captureOwnedProbe(m)
			target := proxies["node"].Adapter()
			if kind == "direct" {
				target = &probeLeaf{id: "leaf-1", tp: C.Direct}
			}
			if kind == "same-name-new-instance" {
				target = &probeLeaf{id: "leaf-2", tp: C.Vless}
			}
			if kind == "old-lease" {
				EndOwnedProbe("round")
				BeginOwnedProbe("new", "connectivity.verstro.com", "node", time.Second)
			}
			token := "round"
			if kind == "old-lease" {
				token = "new"
			}
			BindOwnedProbe(token, "192.0.2.2:41001", "198.18.0.9:443")
			a, b := net.Pipe()
			defer b.Close()
			c := probeConnFor(a, target)
			defer c.Close()
			defer recordOwnedProbe(mark, ownedProbe.rule, c)()
			if ReadOwnedProbe(token) != "unknown" {
				t.Fatal("false source")
			}
		})
	}
}

type probeLeaf struct {
	dial func(context.Context, *C.Metadata) (C.Conn, error)
	C.Proxy
	id string
	tp C.AdapterType
}

func (p *probeLeaf) Name() string           { return "node" }
func (p *probeLeaf) Type() C.AdapterType    { return p.tp }
func (p *probeLeaf) Id() string             { return p.id }
func (p *probeLeaf) ProxyInfo() C.ProxyInfo { return C.ProxyInfo{} }

type probeConn struct {
	N.ExtendedConn
	netConn net.Conn
	hops    []C.ProbeHop
}

func (c *probeConn) Close() error            { return c.netConn.Close() }
func (c *probeConn) ProbeHops() []C.ProbeHop { return c.hops }
func probeConnFor(n net.Conn, a C.ProxyAdapter) C.Conn {
	return &probeConn{ExtendedConn: N.NewExtendedConn(n), netConn: n, hops: []C.ProbeHop{{ID: a.(interface{ Id() string }).Id(), Type: a.Type(), IndependentTCP: true}}}
}

func (p *probeLeaf) Adapter() C.ProxyAdapter { return p }

func TestOwnedProbeCancellationDrainsDial(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	mark := captureOwnedProbe(probeMetadata())
	a, b := net.Pipe()
	defer b.Close()
	ctx, finish := ownedProbeDial(mark, ownedProbe.rule, a)
	EndOwnedProbe("round")
	select {
	case <-ctx.Done():
	case <-time.After(time.Second):
		t.Fatal("dial not cancelled")
	}
	if BeginOwnedProbe("next", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("new round before physical drain")
	}
	finish()
	if !BeginOwnedProbe("next", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("not drained")
	}
}

func TestOwnedProbeAmbiguityNeverRecovers(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	mark := captureOwnedProbe(probeMetadata())
	a, b := net.Pipe()
	defer b.Close()
	c := probeConnFor(a, proxies["node"].Adapter())
	defer c.Close()
	endA := recordOwnedProbe(mark, ownedProbe.rule, c)
	defer endA()
	endB := recordOwnedProbe(mark, ownedProbe.rule, c)
	endB()
	endC := recordOwnedProbe(mark, ownedProbe.rule, c)
	defer endC()
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	if ReadOwnedProbe("round") != "unknown" {
		t.Fatal("ambiguity forgotten")
	}
}
func TestOwnedProbeOwnerAndReload(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	m := probeMetadata()
	m.ProbeGeneration = 0
	if captureOwnedProbe(m).lease != nil {
		t.Fatal("extra TUN owner accepted")
	}
	m = probeMetadata()
	probegeneration.InvalidateTun()
	if captureOwnedProbe(m).lease != nil {
		t.Fatal("old inbound restamped")
	}
	if ReadOwnedProbe("round") != "unknown" {
		t.Fatal("reload accepted")
	}
}
func TestOwnedProbeScopeLogSuppression(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	mark := captureOwnedProbe(probeMetadata())
	if isOwnedProbeSocket(mark, ownedProbe.rule) {
		t.Fatal("unbound logging suppressed")
	}
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	if !isOwnedProbeSocket(mark, ownedProbe.rule) {
		t.Fatal("own socket not recognized")
	}
	m := probeMetadata()
	m.RawSrcAddr = &net.TCPAddr{IP: net.ParseIP("192.0.2.2"), Port: 41002}
	if isOwnedProbeSocket(captureOwnedProbe(m), ownedProbe.rule) {
		t.Fatal("other socket logging suppressed")
	}
}
func TestOwnedProbeActualTCPHandler(t *testing.T) {
	probeFixture(t)
	oldStatus := Status()
	OnRunning()
	defer status.Store(oldStatus)
	remote, peer := net.Pipe()
	defer peer.Close()
	proxies["node"].(*probeLeaf).dial = func(ctx context.Context, m *C.Metadata) (C.Conn, error) {
		return probeConnFor(remote, proxies["node"].Adapter()), nil
	}
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	input, app := net.Pipe()
	defer app.Close()
	m := probeMetadata()
	m.DstIP = netip.MustParseAddr("198.18.0.9")
	m.DstPort = 443
	m.SrcIP = netip.MustParseAddr("192.0.2.2")
	m.SrcPort = 41001
	done := make(chan struct{})
	go func() { Tunnel.HandleTCPConn(input, m); close(done) }()
	go func() { _, _ = app.Write([]byte("synthetic TLS bytes")) }()
	_ = peer.SetReadDeadline(time.Now().Add(time.Second))
	var buf [32]byte
	if _, e := peer.Read(buf[:]); e != nil {
		t.Fatal(e)
	}
	if ReadOwnedProbe("round") != "matched" {
		t.Fatal("actual hook missing")
	}
	EndOwnedProbe("round")
	select {
	case <-done:
	case <-time.After(time.Second):
		t.Fatal("actual flow not closed")
	}
	WaitOwnedProbeDrain()
}

func (p *probeLeaf) DialContext(ctx context.Context, m *C.Metadata) (C.Conn, error) {
	return p.dial(ctx, m)
}
func (c *probeConn) Chains() C.Chain               { return C.Chain{"node"} }
func (c *probeConn) ProviderChains() C.Chain       { return nil }
func (c *probeConn) AppendToChains(C.ProxyAdapter) {}
func (c *probeConn) RemoteDestination() string     { return "synthetic" }
func TestOwnedProbeDialNeverRetries(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	mark := captureOwnedProbe(probeMetadata())
	calls := 0
	_, _ = dialOwnedOrRetry(mark, ownedProbe.rule, context.Background(), func(context.Context) (C.Conn, error) { calls++; return nil, context.DeadlineExceeded }, nil)
	if calls != 1 {
		t.Fatal(calls)
	}
}

func (p *probeLeaf) OwnedProbeExclusive() bool { return true }
