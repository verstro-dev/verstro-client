package core

import (
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/component/listenerownership"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/listener"
)

type ProxySelectionSnapshot struct {
	Endpoint     *ListenerEndpoint           `json:"endpoint,omitempty"`
	Schema       string                      `json:"schema"`
	Serial       uint64                      `json:"serial"`
	Ready        bool                        `json:"ready"`
	Mode         string                      `json:"mode"`
	Global       string                      `json:"global"`
	Primary      string                      `json:"primary"`
	Selected     string                      `json:"selected"`
	ConcreteLeaf bool                        `json:"concreteLeaf"`
	LeafIDHash   string                      `json:"leafIdHash,omitempty"`
	Listener     *listenerownership.Snapshot `json:"listener,omitempty"`
}

var proxySelectionSerial uint64

// The caller holds configMu and selectMu while copying the live selection.
func snapshotProxySelection(proxies map[string]C.Proxy, names []string, mode string, ready bool) ProxySelectionSnapshot {
	proxySelectionSerial++
	if proxySelectionSerial > 9007199254740991 {
		proxySelectionSerial = 1
	}
	s := ProxySelectionSnapshot{Schema: "verstro.native-selection/v1", Serial: proxySelectionSerial, Mode: mode, Ready: ready}
	selector := func(name string) (interface {
		Now() string
		Hidden() bool
	}, bool) {
		p := proxies[name]
		if p == nil || p.Type() != C.Selector {
			return nil, false
		}
		wrapped, ok := p.(*adapter.Proxy)
		if !ok {
			return nil, false
		}
		v, ok := wrapped.ProxyAdapter.(interface {
			Now() string
			Hidden() bool
		})
		return v, ok
	}
	if v, ok := selector("GLOBAL"); ok {
		s.Global = v.Now()
	}
	for _, name := range names {
		if name == "GLOBAL" {
			continue
		}
		v, ok := selector(name)
		if !ok || v.Hidden() {
			continue
		}
		s.Primary, s.Selected = name, v.Now()
		break
	}
	if p := proxies[s.Selected]; p != nil {
		switch p.Type() {
		case C.Selector, C.URLTest, C.Fallback, C.Relay, C.LoadBalance, C.Direct, C.Reject, C.RejectDrop, C.Compatible, C.Pass, C.PassRule, C.Dns:
		default:
			s.ConcreteLeaf = true
		}
	}
	if listenerownership.Enabled {
		attachListenerOwnership(&s, proxies, listener.GetMixedOwnership())
	}
	return s
}

func attachListenerOwnership(s *ProxySelectionSnapshot, proxies map[string]C.Proxy, view *listenerownership.Snapshot) {
	if !s.Ready || view == nil {
		return
	}
	p := proxies[s.Selected]
	if p == nil || (p.Type() != C.Vless && p.Type() != C.Shadowsocks) {
		return
	}
	id, ok := p.Adapter().(interface{ Id() string })
	if !ok || id.Id() == "" {
		return
	}
	s.LeafIDHash = listenerownership.Hash(id.Id())
	s.Listener = view
	if s.ConcreteLeaf && s.Mode == "global" && s.Primary != "" && s.Global == s.Primary && view.Open {
		s.Endpoint = selectedListenerEndpoint(p)
	}
}
