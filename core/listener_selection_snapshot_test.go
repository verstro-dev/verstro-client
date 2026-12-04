//go:build verstro_listener_qa

package core

import (
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/component/listenerownership"
	C "github.com/metacubex/mihomo/constant"
	"net"
	"testing"
)

func TestSelectionCopiesListenerOwnershipAndLeafIdentity(t *testing.T) {
	leaf := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{Name: "sg", Type: C.Vless}))
	proxies := map[string]C.Proxy{"sg": leaf}
	owner := listenerownership.New(&net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 7890})
	defer owner.Close()
	s := ProxySelectionSnapshot{Selected: "sg", Ready: true}
	attachListenerOwnership(&s, proxies, owner.Snapshot())
	if s.Listener == nil || s.LeafIDHash == "" || s.Listener.Port != 7890 {
		t.Fatal("ownership missing")
	}
	owner.Close()
	if !s.Listener.Open {
		t.Fatal("snapshot was a live mutable object")
	}
	if s.LeafIDHash != listenerownership.Hash(leaf.Adapter().(interface{ Id() string }).Id()) {
		t.Fatal("name was mistaken for actual adapter ID")
	}
}
