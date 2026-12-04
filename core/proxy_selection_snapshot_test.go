package core

import (
	"encoding/json"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

type selectionFixture struct {
	*outbound.Base
	now    string
	hidden bool
}

func (s *selectionFixture) Now() string  { return s.now }
func (s *selectionFixture) Hidden() bool { return s.hidden }

func TestGetProxiesCopiesNativeSelectionBeforeUnlock(t *testing.T) {
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	oldNames, oldMode := append([]string(nil), config.GetProxyNameList()...), tunnel.Mode()
	oldInit, oldRunning := isInit.Load(), isRunning.Load()
	t.Cleanup(func() {
		tunnel.UpdateProxies(oldProxies, oldProviders)
		config.SetProxyNameList(oldNames)
		tunnel.SetMode(oldMode)
		isInit.Store(oldInit)
		isRunning.Store(oldRunning)
	})
	route := &selectionFixture{Base: outbound.NewBase(outbound.BaseOption{Name: "route", Type: C.Selector}), now: "us"}
	other := &selectionFixture{Base: outbound.NewBase(outbound.BaseOption{Name: "other", Type: C.Selector}), now: "sg"}
	global := &selectionFixture{Base: outbound.NewBase(outbound.BaseOption{Name: "GLOBAL", Type: C.Selector}), now: "route"}
	proxies := map[string]C.Proxy{
		"GLOBAL": adapter.NewProxy(global), "route": adapter.NewProxy(route), "other": adapter.NewProxy(other),
		"sg": adapter.NewProxy(outbound.NewBase(outbound.BaseOption{Name: "sg", Type: C.Vless})),
		"us": adapter.NewProxy(outbound.NewBase(outbound.BaseOption{Name: "us", Type: C.Vless})),
	}
	tunnel.UpdateProxies(proxies, nil)
	config.SetProxyNameList([]string{"GLOBAL", "route", "other", "sg", "us"})
	tunnel.SetMode(tunnel.Global)
	isInit.Store(true)
	isRunning.Store(true)
	data := handleGetProxies()
	// Mutation after the handler must not change its copied selection witness.
	route.now = "sg"
	tunnel.SetMode(tunnel.Rule)
	encoded, err := json.Marshal(data)
	if err != nil {
		t.Fatal(err)
	}
	var value map[string]any
	if err := json.Unmarshal(encoded, &value); err != nil {
		t.Fatal(err)
	}
	selection, ok := value["selection"].(map[string]any)
	if !ok {
		t.Fatalf("native selection snapshot missing: %s", encoded)
	}
	if len(selection) != 8 || selection["schema"] != "verstro.native-selection/v1" {
		t.Fatalf("unexpected snapshot shape: %#v", selection)
	}
	if selection["mode"] != "global" || selection["global"] != "route" || selection["primary"] != "route" || selection["selected"] != "us" || selection["ready"] != true || selection["concreteLeaf"] != true {
		t.Fatalf("wrong native snapshot: %#v", selection)
	}
	if serial, ok := selection["serial"].(float64); !ok || serial <= 0 {
		t.Fatal("snapshot serial missing")
	}
}

func TestSelectionSnapshotRejectsGroupsAndBuiltinRoutesAsProxyLeaves(t *testing.T) {
	for _, kind := range []C.AdapterType{C.Selector, C.URLTest, C.Fallback, C.Relay, C.LoadBalance, C.Direct, C.Reject, C.RejectDrop, C.Compatible, C.Pass, C.PassRule, C.Dns} {
		route := adapter.NewProxy(&selectionFixture{Base: outbound.NewBase(outbound.BaseOption{Name: "route", Type: C.Selector}), now: "target"})
		proxies := map[string]C.Proxy{"route": route, "target": adapter.NewProxy(outbound.NewBase(outbound.BaseOption{Name: "target", Type: kind}))}
		configMu.Lock()
		selectMu.Lock()
		snapshot := snapshotProxySelection(proxies, []string{"route"}, "global", true)
		selectMu.Unlock()
		configMu.Unlock()
		if snapshot.ConcreteLeaf {
			t.Fatalf("accepted non-proxy leaf %s", kind.String())
		}
	}
}

func TestSelectionSnapshotSkipsHiddenSelectorAndKeepsReadiness(t *testing.T) {
	proxies := map[string]C.Proxy{
		"hidden": adapter.NewProxy(&selectionFixture{Base: outbound.NewBase(outbound.BaseOption{Name: "hidden", Type: C.Selector}), now: "sg", hidden: true}),
		"route":  adapter.NewProxy(&selectionFixture{Base: outbound.NewBase(outbound.BaseOption{Name: "route", Type: C.Selector}), now: "sg"}),
		"sg":     adapter.NewProxy(outbound.NewBase(outbound.BaseOption{Name: "sg", Type: C.Shadowsocks})),
	}
	configMu.Lock()
	selectMu.Lock()
	a := snapshotProxySelection(proxies, []string{"hidden", "route"}, "rule", false)
	b := snapshotProxySelection(proxies, []string{"hidden", "route"}, "rule", false)
	selectMu.Unlock()
	configMu.Unlock()
	if a.Primary != "route" || a.Selected != "sg" || !a.ConcreteLeaf || a.Ready || a.Mode != "rule" || b.Serial <= a.Serial {
		t.Fatalf("wrong snapshot %#v", a)
	}
}
