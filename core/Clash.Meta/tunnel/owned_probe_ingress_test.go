package tunnel

import (
	"context"
	"fmt"
	P "github.com/metacubex/mihomo/component/process"
	S "github.com/metacubex/mihomo/component/sniffer"
	C "github.com/metacubex/mihomo/constant"
	CS "github.com/metacubex/mihomo/constant/sniffer"
	"io"
	"net"
	"net/netip"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

type reviewMatcher struct{}

func (reviewMatcher) MatchDomain(string) bool { return true }

type reviewGateConn struct {
	net.Conn
	once             sync.Once
	entered, release chan struct{}
}

func (c *reviewGateConn) Read([]byte) (int, error) {
	c.once.Do(func() { close(c.entered) })
	<-c.release
	return 0, io.EOF
}
func TestOwnedProbeCancelledDuringSniffMustNotDial(t *testing.T) {
	probeFixture(t)
	oldStatus, oldSniffer, oldEnable, oldProcess := Status(), snifferDispatcher, sniffingEnable, FindProcessMode()
	OnRunning()
	SetFindProcessMode(P.FindProcessOff)
	defer func() {
		status.Store(oldStatus)
		snifferDispatcher = oldSniffer
		sniffingEnable = oldEnable
		SetFindProcessMode(oldProcess)
	}()
	sd, err := S.NewDispatcher(&S.Config{Enable: true, ForceDomain: []C.DomainMatcher{reviewMatcher{}}, Sniffers: map[CS.Type]S.SnifferConfig{CS.TLS: {}}})
	if err != nil {
		t.Fatal(err)
	}
	UpdateSniffer(sd)
	var dials atomic.Int32
	proxies["DIRECT"] = &probeLeaf{id: "direct", tp: C.Direct, dial: func(ctx context.Context, m *C.Metadata) (C.Conn, error) { dials.Add(1); return nil, context.Canceled }}
	if !BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("begin")
	}
	a, b := net.Pipe()
	defer a.Close()
	defer b.Close()
	gate := &reviewGateConn{Conn: a, entered: make(chan struct{}), release: make(chan struct{})}
	m := probeMetadata()
	m.DstIP = netip.MustParseAddr("203.0.113.9")
	m.DstPort = 443
	m.SrcIP = netip.MustParseAddr("192.0.2.2")
	m.SrcPort = 41001
	done := make(chan struct{})
	go func() { Tunnel.HandleTCPConn(gate, m); close(done) }()
	select {
	case <-gate.entered:
	case <-time.After(time.Second):
		t.Fatal("not sniffing")
	}
	if !BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443") {
		t.Fatal("bind")
	}
	EndOwnedProbe("round")
	drained := make(chan struct{})
	go func() { WaitOwnedProbeDrain(); close(drained) }()
	select {
	case <-drained:
		t.Error("release returned while bound sniff handler still blocked")
	case <-time.After(30 * time.Millisecond):
	}
	close(gate.release)
	select {
	case <-drained:
	case <-time.After(8 * time.Second):
		t.Fatal("drain not done")
	}
	select {
	case <-done:
	case <-time.After(8 * time.Second):
		t.Fatal("handler not done")
	}
	if n := dials.Load(); n != 0 {
		t.Fatalf("after release returned, retired probe performed %d DIRECT dial(s)", n)
	}
}
func (p *probeLeaf) Unwrap(*C.Metadata, bool) C.Proxy { return nil }

// 只等入站登记就能进入 TLS，嗅探/远端 dial 尚未发生；非本轮连接既不关闭也不阻塞 release。
func TestOwnedProbeIngressAckAndUnrelatedIsolation(t *testing.T) {
	probeFixture(t)
	if !BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("begin")
	}
	ownA, ownB := net.Pipe()
	defer ownA.Close()
	defer ownB.Close()
	otherA, otherB := net.Pipe()
	defer otherA.Close()
	defer otherB.Close()
	ownMark := captureOwnedProbe(probeMetadata())
	otherMetadata := probeMetadata()
	otherMetadata.RawSrcAddr = &net.TCPAddr{IP: net.ParseIP("192.0.2.2"), Port: 41002}
	ownDone := observeOwnedIngress(ownMark, ownA)
	otherDone := observeOwnedIngress(captureOwnedProbe(otherMetadata), otherA)
	defer otherDone()
	if !BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443") || !AwaitOwnedProbeIngress("round") {
		t.Fatal("ingress ack before TLS unavailable")
	}
	if ReadOwnedProbe("round") != "unknown" {
		t.Fatal("ingress ack is not a dial receipt")
	}
	EndOwnedProbe("round")
	if AwaitOwnedProbeIngress("round") {
		t.Fatal("stale ack")
	}
	_ = ownB.SetReadDeadline(time.Now().Add(time.Second))
	if _, err := ownB.Read(make([]byte, 1)); err != io.EOF {
		t.Fatalf("owned inbound not closed: %v", err)
	}
	ownDone()
	drained := make(chan struct{})
	go func() { WaitOwnedProbeDrain(); close(drained) }()
	select {
	case <-drained:
	case <-time.After(time.Second):
		t.Fatal("unrelated handler blocked release")
	}
	sent := make(chan error, 1)
	go func() { _, err := otherA.Write([]byte{1}); sent <- err }()
	_ = otherB.SetReadDeadline(time.Now().Add(time.Second))
	if _, err := otherB.Read(make([]byte, 1)); err != nil {
		t.Fatalf("unrelated socket affected: %v", err)
	}
	if err := <-sent; err != nil {
		t.Fatal(err)
	}
}

func TestOwnedProbeIngressAbsentExpiresWithoutSuccess(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", 20*time.Millisecond)
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	if AwaitOwnedProbeIngress("round") {
		t.Fatal("missing ingress accepted")
	}
	EndOwnedProbe("round")
	WaitOwnedProbeDrain()
}

func TestOwnedProbeRetiredRuleCannotEnterOrdinaryRetry(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	mark := captureOwnedProbe(probeMetadata())
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	EndOwnedProbe("round")
	a, b := net.Pipe()
	defer a.Close()
	defer b.Close()
	ctx, cleanup := ownedProbeDial(mark, nil, a)
	defer cleanup()
	calls := 0
	_, err := dialOwnedOrRetry(mark, nil, ctx, func(context.Context) (C.Conn, error) { calls++; return nil, context.Canceled }, nil)
	if err != context.Canceled || calls != 0 {
		t.Fatalf("retired fallback: calls=%d error=%v", calls, err)
	}
}
func TestOwnedProbeDoesNotCancelOtherTuple(t *testing.T) {
	probeFixture(t)
	if !BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("begin")
	}
	m := probeMetadata()
	m.RawSrcAddr = &net.TCPAddr{IP: net.ParseIP("192.0.2.2"), Port: 41002}
	other := captureOwnedProbe(m)
	if !BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443") {
		t.Fatal("bind")
	}
	a, b := net.Pipe()
	defer a.Close()
	defer b.Close()
	ctx, finish := ownedProbeDial(other, ownedProbe.rule, a)
	defer finish()
	EndOwnedProbe("round")
	if ctx.Err() != nil {
		t.Fatal("revoking own 41001 cancelled unrelated same-host 41002 dial")
	}
}

func TestOwnedProbeCancelBeforeBindCannotDial(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	mark := captureOwnedProbe(probeMetadata())
	rule := ownedProbe.rule
	a, b := net.Pipe()
	defer a.Close()
	defer b.Close()
	result := make(chan int, 1)
	go func() {
		ctx, cleanup := ownedProbeDial(mark, rule, a)
		defer cleanup()
		calls := 0
		_, _ = dialOwnedOrRetry(mark, rule, ctx, func(context.Context) (C.Conn, error) { calls++; return nil, context.Canceled }, nil)
		result <- calls
	}()
	EndOwnedProbe("round")
	select {
	case calls := <-result:
		if calls != 0 {
			t.Fatalf("unclassified retired exception dialed %d times", calls)
		}
	case <-time.After(time.Second):
		t.Fatal("unclassified wait did not finish")
	}
}

func TestOwnedProbeRetiredScopedResolveCannotFallThrough(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	m := probeMetadata()
	mark := captureOwnedProbe(m)
	EndOwnedProbe("round")
	_, _, err := resolveTCPMetadata(mark, m)
	if err != context.Canceled {
		t.Fatalf("retired dedicated flow fell through: %v", err)
	}
}

func TestOwnedProbeLateBindCancelsAlreadyStartedFallback(t *testing.T) {
	probeFixture(t)
	if !BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second) {
		t.Fatal("begin")
	}
	m := probeMetadata()
	m.Host = ""
	mark := captureOwnedProbe(m)
	a, b := net.Pipe()
	defer a.Close()
	defer b.Close()
	handlerDone := observeOwnedIngress(mark, a)
	defer handlerDone()
	ctx, done := ownedProbeDial(mark, nil, a)
	defer done()
	if ctx.Err() != nil {
		t.Fatal("ordinary fallback already cancelled")
	}
	if !BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443") {
		t.Fatal("bind")
	}
	if AwaitOwnedProbeIngress("round") || OwnedProbeReleaseSafe("round") {
		t.Fatal("unreviewed fallback claimed safe ownership")
	}
	EndOwnedProbe("round")
	select {
	case <-ctx.Done():
	case <-time.After(80 * time.Millisecond):
		t.Fatal("exact late-bound socket cancelled, but already-started ordinary remote dial ctx remains alive")
	}
}

func TestOwnedProbeLateBindClosesExistingAndLateRemote(t *testing.T) {
	for _, late := range []bool{false, true} {
		t.Run(fmt.Sprint(late), func(t *testing.T) {
			probeFixture(t)
			BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
			mark := captureOwnedProbe(probeMetadata())
			in, app := net.Pipe()
			defer in.Close()
			defer app.Close()
			finish := observeOwnedIngress(mark, in)
			defer finish()
			remote, peer := net.Pipe()
			defer remote.Close()
			defer peer.Close()
			if !late {
				stop := closeRemoteOnProbeCancel(mark, remote)
				defer stop()
			}
			BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
			if !AwaitOwnedProbeIngress("round") {
				t.Fatal("ack")
			}
			EndOwnedProbe("round")
			select {
			case <-mark.ctx.Done():
			case <-time.After(time.Second):
				t.Fatal("mark not cancelled")
			}
			if late {
				stop := closeRemoteOnProbeCancel(mark, remote)
				defer stop()
			}
			_ = peer.SetReadDeadline(time.Now().Add(time.Second))
			if _, err := peer.Read(make([]byte, 1)); err != io.EOF {
				t.Fatalf("remote not closed: %v", err)
			}
		})
	}
}
func TestOwnedProbeUnacknowledgedReleaseIsUnknown(t *testing.T) {
	probeFixture(t)
	BeginOwnedProbe("round", "connectivity.verstro.com", "node", time.Second)
	if !OwnedProbeReleaseSafe("round") {
		t.Fatal("no socket lease should release")
	}
	BindOwnedProbe("round", "192.0.2.2:41001", "198.18.0.9:443")
	if OwnedProbeReleaseSafe("round") {
		t.Fatal("missing ingress must fail closed")
	}
	EndOwnedProbe("round")
	WaitOwnedProbeDrain()
	if OwnedProbeReleaseSafe("round") {
		t.Fatal("empty drain cannot invent ack")
	}
}
