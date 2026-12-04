package tunnel

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/hex"
	"errors"
	"io"
	"math/big"
	"net"
	"net/netip"
	"strconv"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/dialer"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/transport/vmess"
)

// A real loopback TLS peer delays its certificate flight, as a retransmission can.
// Trust is an explicit fixture pin; no global root store or verification bypass.
type verifiedTLSDialer struct {
	address string
	tls     vmess.TLSConfig
}

func (v *verifiedTLSDialer) DialContext(ctx context.Context, _ *C.Metadata) (net.Conn, error) {
	conn, err := dialer.DialContext(ctx, "tcp", v.address)
	if err != nil {
		return nil, err
	}
	secure, err := vmess.StreamTLSConn(ctx, conn, &v.tls)
	if err != nil {
		_ = conn.Close()
	}
	return secure, err
}

func delayedTLSFixture(t *testing.T, delay time.Duration, badPin bool) *verifiedTLSDialer {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	cert := &x509.Certificate{SerialNumber: big.NewInt(1), Subject: pkix.Name{CommonName: "setup.test"}, DNSNames: []string{"setup.test"}, NotBefore: time.Now().Add(-time.Hour), NotAfter: time.Now().Add(time.Hour), KeyUsage: x509.KeyUsageDigitalSignature}
	der, err := x509.CreateCertificate(rand.Reader, cert, cert, &key.PublicKey, key)
	if err != nil {
		t.Fatal(err)
	}
	peer := tls.Certificate{Certificate: [][]byte{der}, PrivateKey: key}
	pin := sha256.Sum256(der)
	if badPin {
		pin[0] ^= 1
	}
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	stopped, stop := context.WithCancel(context.Background())
	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		raw, err := listener.Accept()
		if err != nil {
			return
		}
		defer raw.Close()
		stopClose := context.AfterFunc(stopped, func() { _ = raw.Close() })
		defer stopClose()
		server := tls.Server(raw, &tls.Config{MinVersion: tls.VersionTLS13, GetCertificate: func(*tls.ClientHelloInfo) (*tls.Certificate, error) {
			timer := time.NewTimer(delay)
			defer timer.Stop()
			select {
			case <-timer.C:
				return &peer, nil
			case <-stopped.Done():
				return nil, stopped.Err()
			}
		}})
		if server.HandshakeContext(stopped) == nil {
			<-stopped.Done()
		}
	}()
	t.Cleanup(func() { stop(); _ = listener.Close(); wg.Wait() })
	_, portText, _ := net.SplitHostPort(listener.Addr().String())
	port, _ := strconv.Atoi(portText)
	proxy := &verifiedTLSDialer{address: net.JoinHostPort("127.0.0.1", strconv.Itoa(port)), tls: vmess.TLSConfig{Host: "setup.test", ClientFingerprint: "chrome", FingerPrint: hex.EncodeToString(pin[:])}}
	return proxy
}

func setupDestination() *C.Metadata {
	return &C.Metadata{NetWork: C.TCP, Type: C.HTTP, DstIP: netip.MustParseAddr("192.0.2.10"), DstPort: 443}
}

func TestOrdinaryTCPSetupDelayedVerifiedTLS(t *testing.T) {
	probeFixture(t)
	proxy := delayedTLSFixture(t, 5200*time.Millisecond, false)
	ctx, cancel := ownedProbeDial(probeMark{}, nil, nil)
	defer cancel()
	conn, err := proxy.DialContext(ctx, setupDestination())
	if err != nil {
		t.Fatalf("verified TLS flight after retransmission budget: %v", err)
	}
	_ = conn.Close()
}

func TestOrdinaryTCPSetupKeepsEarlierCancellation(t *testing.T) {
	probeFixture(t)
	proxy := delayedTLSFixture(t, 5200*time.Millisecond, false)
	parent, cancelParent := context.WithCancel(context.Background())
	ctx, cancel := ownedProbeDial(probeMark{ctx: parent}, nil, nil)
	defer cancel()
	timer := time.AfterFunc(100*time.Millisecond, cancelParent)
	defer timer.Stop()
	defer cancelParent()
	start := time.Now()
	conn, err := proxy.DialContext(ctx, setupDestination())
	if conn != nil {
		_ = conn.Close()
	}
	if err == nil || !errors.Is(ctx.Err(), context.Canceled) || time.Since(start) > 2*time.Second {
		t.Fatalf("earlier cancellation lost: %v, %v", ctx.Err(), err)
	}
}

func TestOrdinaryTCPSetupRejectsWrongCertificatePin(t *testing.T) {
	probeFixture(t)
	proxy := delayedTLSFixture(t, 0, true)
	ctx, cancel := ownedProbeDial(probeMark{}, nil, nil)
	defer cancel()
	conn, err := proxy.DialContext(ctx, setupDestination())
	if conn != nil {
		_ = conn.Close()
	}
	if err == nil {
		t.Fatal("wrong TLS certificate pin accepted")
	}
	if ctx.Err() != nil {
		t.Fatalf("certificate rejection was only a timeout: %v", ctx.Err())
	}
}

type blockedSetupConn struct {
	C.Conn
	entered, closed      chan struct{}
	enterOnce, closeOnce sync.Once
}

func (c *blockedSetupConn) NeedHandshake() bool { return true }
func (c *blockedSetupConn) Write([]byte) (int, error) {
	c.enterOnce.Do(func() { close(c.entered) })
	<-c.closed
	return 0, net.ErrClosed
}
func (c *blockedSetupConn) Close() error {
	c.closeOnce.Do(func() { close(c.closed); _ = c.Conn.Close() })
	return nil
}

// Exercise the real handler, including its lazy NeedHandshake.Write branch.
func TestOrdinaryTCPSetupBoundsEarlyWrite(t *testing.T) {
	probeFixture(t)
	oldStatus := status.Load()
	status.Store(Running)
	t.Cleanup(func() { status.Store(oldStatus) })
	inbound, user := net.Pipe()
	remote, peer := net.Pipe()
	proxy := &probeLeaf{id: "setup-only", tp: C.Vless}
	blocked := &blockedSetupConn{Conn: probeConnFor(remote, proxy), entered: make(chan struct{}), closed: make(chan struct{})}
	captured := make(chan context.Context, 1)
	proxy.dial = func(ctx context.Context, _ *C.Metadata) (C.Conn, error) { captured <- ctx; return blocked, nil }
	proxies["node"] = proxy
	metadata := setupDestination()
	metadata.SpecialProxy = "node"
	exited := make(chan struct{})
	go func() { defer close(exited); Tunnel.HandleTCPConn(inbound, metadata) }()
	t.Cleanup(func() {
		_ = blocked.Close()
		_ = peer.Close()
		_ = user.Close()
		_ = inbound.Close()
		select {
		case <-exited:
		case <-time.After(time.Second):
			t.Error("setup handler did not join")
		}
	})
	go func() { _, _ = user.Write([]byte("client-first-flight")) }()
	var ctx context.Context
	select {
	case ctx = <-captured:
	case <-time.After(time.Second):
		t.Fatal("real handler did not dial")
	}
	select {
	case <-blocked.entered:
	case <-time.After(time.Second):
		t.Fatal("real handler did not reach early write")
	}
	deadline, ok := ctx.Deadline()
	if !ok {
		t.Fatal("setup has no deadline")
	}
	timer := time.NewTimer(time.Until(deadline) + 500*time.Millisecond)
	defer timer.Stop()
	select {
	case <-exited:
		if ctx.Err() == nil {
			t.Fatal("test did not exercise cancellation")
		}
	case <-timer.C:
		t.Fatal("early write survived the actual setup deadline")
	}
}

func TestOrdinaryTCPSetupWatcherDetachesBeforeForwarding(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	conn, peer := net.Pipe()
	defer conn.Close()
	defer peer.Close()
	stop := closeRemoteOnContextCancel(ctx, conn)
	stop()
	cancel()
	written := make(chan error, 1)
	go func() { _, err := conn.Write([]byte("live")); written <- err }()
	_ = peer.SetReadDeadline(time.Now().Add(time.Second))
	buf := make([]byte, 4)
	if _, err := peer.Read(buf); err != nil || string(buf) != "live" {
		t.Fatalf("setup cancellation closed established forwarding: %v", err)
	}
	if err := <-written; err != nil {
		t.Fatal(err)
	}
}

func TestOrdinaryTCPSetupPreservesOwnedLeaseDeadline(t *testing.T) {
	probeFixture(t)
	proxy := delayedTLSFixture(t, 5200*time.Millisecond, false)
	if !BeginOwnedProbe("setup-owned", "connectivity.verstro.com", "node", 200*time.Millisecond) {
		t.Fatal("begin")
	}
	mark := captureOwnedProbe(probeMetadata())
	defer mark.cancel()
	if !BindOwnedProbe("setup-owned", "192.0.2.2:41001", "198.18.0.9:443") {
		t.Fatal("bind")
	}
	inbound, peer := net.Pipe()
	defer inbound.Close()
	defer peer.Close()
	ctx, cancel := ownedProbeDial(mark, ownedProbe.rule, inbound)
	defer cancel()
	start := time.Now()
	conn, err := proxy.DialContext(ctx, setupDestination())
	if conn != nil {
		_ = conn.Close()
	}
	if err == nil || ctx.Err() == nil || time.Since(start) > 2*time.Second {
		t.Fatalf("owned lease was extended: %v, %v", ctx.Err(), err)
	}
}

// A regression that leaves the setup watcher attached would kill this real
// forwarding handler when its captured setup context expires.
func TestOrdinaryTCPSetupDoesNotExpireEstablishedForwarding(t *testing.T) {
	probeFixture(t)
	oldStatus := status.Load()
	status.Store(Running)
	t.Cleanup(func() { status.Store(oldStatus) })
	inbound, user := net.Pipe()
	remote, peer := net.Pipe()
	proxy := &probeLeaf{id: "long-lived", tp: C.Vless}
	captured := make(chan context.Context, 1)
	proxy.dial = func(ctx context.Context, _ *C.Metadata) (C.Conn, error) {
		captured <- ctx
		return probeConnFor(remote, proxy), nil
	}
	proxies["node"] = proxy
	metadata := setupDestination()
	metadata.SpecialProxy = "node"
	exited := make(chan struct{})
	go func() { defer close(exited); Tunnel.HandleTCPConn(inbound, metadata) }()
	t.Cleanup(func() {
		_ = user.Close()
		_ = peer.Close()
		_ = remote.Close()
		_ = inbound.Close()
		select {
		case <-exited:
		case <-time.After(time.Second):
			t.Error("forwarding handler did not join")
		}
	})
	var ctx context.Context
	select {
	case ctx = <-captured:
	case <-time.After(time.Second):
		t.Fatal("did not enter actual handler")
	}
	transfer := func(payload string) {
		t.Helper()
		_ = user.SetWriteDeadline(time.Now().Add(2 * time.Second))
		_ = peer.SetReadDeadline(time.Now().Add(2 * time.Second))
		written := make(chan error, 1)
		go func() { _, err := user.Write([]byte(payload)); written <- err }()
		data := make([]byte, len(payload))
		_, readErr := io.ReadFull(peer, data)
		writeErr := <-written
		if readErr != nil || writeErr != nil || string(data) != payload {
			t.Fatalf("forwarding failed: read=%v write=%v", readErr, writeErr)
		}
	}
	transfer("before-deadline")
	<-ctx.Done()
	transfer("after-deadline")
}
