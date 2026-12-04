//go:build verstro_listener_qa

package core

import (
	"context"
	"encoding/json"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/component/listenerownership"
	C "github.com/metacubex/mihomo/constant"
	"net"
	"net/netip"
	"strings"
	"testing"
)

type endpointNoDial struct{ *outbound.Vless }

func (*endpointNoDial) DialContext(context.Context, *C.Metadata) (C.Conn, error) {
	panic("metadata must never dial")
}
func (*endpointNoDial) ListenPacketContext(context.Context, *C.Metadata) (C.PacketConn, error) {
	panic("metadata must never open UDP")
}
func endpointFixture(t *testing.T, address string, port int, network string) (map[string]C.Proxy, *listenerownership.Snapshot) {
	t.Helper()
	v, e := outbound.NewVless(outbound.VlessOption{Name: "us", Server: address, Port: port, UUID: "00000000-0000-4000-8000-000000000001", Network: network, ServerName: "secret.invalid"})
	if e != nil {
		t.Fatal(e)
	}
	t.Cleanup(func() { v.Close() })
	owner := listenerownership.New(&net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 7890})
	t.Cleanup(owner.Close)
	return map[string]C.Proxy{"us": adapter.NewProxy(&endpointNoDial{v})}, owner.Snapshot()
}
func TestListenerEndpointCopiesSameSelectedInstanceWithoutNetwork(t *testing.T) {
	proxies, owner := endpointFixture(t, "205.185.113.173", 8443, "")
	s := ProxySelectionSnapshot{Ready: true, Mode: "global", Primary: "route", Global: "route", Selected: "us", ConcreteLeaf: true}
	attachListenerOwnership(&s, proxies, owner)
	if s.Endpoint == nil || s.Endpoint.AddressClass != "original_us" || s.Endpoint.Port != 8443 || s.Endpoint.Network != "tcp" || s.Endpoint.DialerProxyConfigured || s.Endpoint.TLS || s.Endpoint.Reality {
		t.Fatalf("%+v", s.Endpoint)
	}
	raw, _ := json.Marshal(s.Endpoint)
	if strings.Contains(string(raw), "secret.invalid") || strings.Contains(string(raw), "00000000") || strings.Contains(string(raw), "205.185") {
		t.Fatal("raw private or address data escaped")
	}
	proxies["us"] = nil
	if s.Endpoint.Port != 8443 || s.Listener.Instance == "" {
		t.Fatal("copied witness changed")
	}
}
func TestListenerEndpointRejectsForeignOrUnboundMetadata(t *testing.T) {
	for _, address := range []string{"example.invalid", "192.0.2.1"} {
		proxies, owner := endpointFixture(t, address, 8443, "")
		s := ProxySelectionSnapshot{Ready: true, Mode: "global", Primary: "route", Global: "route", Selected: "us", ConcreteLeaf: true}
		attachListenerOwnership(&s, proxies, owner)
		if s.Endpoint != nil {
			t.Fatal(address)
		}
	}
	for _, mode := range []string{"not_ready", "not_global", "group", "closed", "not_leaf", "nil"} {
		proxies, owner := endpointFixture(t, "168.144.45.134", 8443, "")
		s := ProxySelectionSnapshot{Ready: true, Mode: "global", Primary: "route", Global: "route", Selected: "us", ConcreteLeaf: true}
		switch mode {
		case "not_ready":
			s.Ready = false
		case "not_global":
			s.Mode = "rule"
		case "group":
			s.Global = "other"
		case "closed":
			owner.Open = false
		case "not_leaf":
			s.ConcreteLeaf = false
		case "nil":
			owner = nil
		}
		attachListenerOwnership(&s, proxies, owner)
		if s.Endpoint != nil {
			t.Fatal(mode)
		}
	}
}

type malformedPublicEndpoint struct{ *outbound.Base }

func (*malformedPublicEndpoint) ListenerDialMetadata() (string, bool, bool, bool) {
	return "tcp", true, true, true
}
func TestListenerEndpointRejectsNoncanonicalPortsAndForeignAddresses(t *testing.T) {
	for _, address := range []string{"205.185.113.173:0", "205.185.113.173:65536", "205.185.113.173:+8443", "205.185.113.173:08443", "205.185.113.173:8443x", "secret@205.185.113.173:8443", "[::1]:8443", "205.185.113.173", "secret.invalid:8443"} {
		p := adapter.NewProxy(&malformedPublicEndpoint{outbound.NewBase(outbound.BaseOption{Name: "us", Type: C.Vless, Addr: address})})
		if selectedListenerEndpoint(p) != nil {
			t.Fatal("invalid endpoint accepted", address)
		}
	}
}

func TestListenerEndpointTrueFlagsComeFromRealVless(t *testing.T) {
	v, e := outbound.NewVless(outbound.VlessOption{BasicOption: outbound.BasicOption{DialerProxy: "private-proxy-name"}, Name: "us", Server: "205.185.113.173", Port: 8443, UUID: "00000000-0000-4000-8000-000000000001", TLS: true, RealityOpts: outbound.RealityOptions{PublicKey: "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA", ShortID: "01"}, ServerName: "private-fixture.invalid"})
	if e != nil {
		t.Fatal(e)
	}
	defer v.Close()
	p := adapter.NewProxy(&endpointNoDial{v})
	value := selectedListenerEndpoint(p)
	if value == nil || !value.TLS || !value.Reality || !value.DialerProxyConfigured {
		t.Fatalf("missing actual flags %+v", value)
	}
	raw, _ := json.Marshal(value)
	for _, secret := range []string{"private-proxy-name", "private-fixture.invalid", "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA", "00000000"} {
		if strings.Contains(string(raw), secret) {
			t.Fatal("private field escaped")
		}
	}
}

type endpointParserNoIO struct{}

func (*endpointParserNoIO) DialContext(context.Context, string, string) (net.Conn, error) {
	panic("parser metadata must never dial")
}
func (*endpointParserNoIO) ListenPacket(context.Context, string, string, netip.AddrPort) (net.PacketConn, error) {
	panic("parser metadata must never open UDP")
}

type endpointRoute struct {
	*outbound.Base
	now string
}

func (r *endpointRoute) Now() string { return r.now }
func (*endpointRoute) Hidden() bool  { return false }
func TestListenerEndpointThroughActualParseProxyWrapper(t *testing.T) {
	for _, flags := range []bool{false, true} {
		mapping := map[string]any{"type": "vless", "name": "us", "server": "205.185.113.173", "port": 8443, "uuid": "00000000-0000-4000-8000-000000000001"}
		if flags {
			mapping["tls"] = true
			mapping["reality-opts"] = map[string]any{"public-key": "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA", "short-id": "01"}
			mapping["dialer-proxy"] = "private-proxy-name"
			mapping["servername"] = "private-fixture.invalid"
		}
		leaf, e := adapter.ParseProxy(mapping, adapter.WithDialerForAPI(&endpointParserNoIO{}))
		if e != nil {
			t.Fatal(e)
		}
		defer leaf.Close()
		global := adapter.NewProxy(&endpointRoute{outbound.NewBase(outbound.BaseOption{Name: "GLOBAL", Type: C.Selector}), "route"})
		route := adapter.NewProxy(&endpointRoute{outbound.NewBase(outbound.BaseOption{Name: "route", Type: C.Selector}), "us"})
		proxies := map[string]C.Proxy{"GLOBAL": global, "route": route, "us": leaf}
		s := snapshotProxySelection(proxies, []string{"GLOBAL", "route", "us"}, "global", true)
		owner := listenerownership.New(&net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 7890})
		defer owner.Close()
		attachListenerOwnership(&s, proxies, owner.Snapshot())
		if s.Serial == 0 || s.Listener == nil || s.LeafIDHash == "" {
			t.Fatal("old identity path missing")
		}
		if s.Endpoint == nil {
			t.Fatal("actual ParseProxy autoClose wrapper lost endpoint metadata")
		}
		if s.Endpoint.AddressClass != "original_us" || s.Endpoint.Port != 8443 || s.Endpoint.Network != "tcp" || s.Endpoint.TLS != flags || s.Endpoint.Reality != flags || s.Endpoint.DialerProxyConfigured != flags {
			t.Fatalf("%+v", s.Endpoint)
		}
		raw, _ := json.Marshal(s.Endpoint)
		if strings.Contains(string(raw), "private-") || strings.Contains(string(raw), "AAAAAAAA") || strings.Contains(string(raw), "00000000") {
			t.Fatal("private metadata escaped wrapper")
		}
	}
}

// The existing mux wrapper is outside this narrow actual-path repair. Do not
// invent an adapter ID or independent transport capability to make it pass.
func TestListenerEndpointKeepsUnsupportedMuxParserChainUnknown(t *testing.T) {
	leaf, e := adapter.ParseProxy(map[string]any{"type": "vless", "name": "us", "server": "205.185.113.173", "port": 8443, "uuid": "00000000-0000-4000-8000-000000000001", "smux": map[string]any{"enabled": true, "protocol": "h2mux"}}, adapter.WithDialerForAPI(&endpointParserNoIO{}))
	if e != nil {
		t.Fatal(e)
	}
	defer leaf.Close()
	if selectedListenerEndpoint(leaf) != nil {
		t.Fatal("unsupported mux invented endpoint metadata")
	}
	owner := listenerownership.New(&net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 7890})
	defer owner.Close()
	s := ProxySelectionSnapshot{Ready: true, Mode: "global", Global: "route", Primary: "route", Selected: "us", ConcreteLeaf: true}
	attachListenerOwnership(&s, map[string]C.Proxy{"us": leaf}, owner.Snapshot())
	if s.Endpoint != nil || s.Listener != nil || s.LeafIDHash != "" {
		t.Fatal("unsupported mux invented listener identity")
	}
}
