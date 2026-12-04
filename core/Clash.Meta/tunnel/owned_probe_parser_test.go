package tunnel_test

import (
	"github.com/metacubex/mihomo/adapter"
	C "github.com/metacubex/mihomo/constant"
	R "github.com/metacubex/mihomo/rules/common"
	T "github.com/metacubex/mihomo/tunnel"
	"testing"
	"time"
)

func TestOwnedProbeRealParsedLeaf(t *testing.T) {
	p, err := adapter.ParseProxy(map[string]any{"name": "synthetic-leaf", "type": "vless", "server": "192.0.2.1", "port": 443, "uuid": "00000000-0000-0000-0000-000000000001", "tls": true})
	if err != nil {
		t.Fatal(err)
	}
	oldRules, oldProxies, oldMode := T.Rules(), T.Proxies(), T.Mode()
	defer func() {
		T.EndOwnedProbe("")
		T.UpdateRules(oldRules, nil, nil)
		T.UpdateProxies(oldProxies, nil)
		T.SetMode(oldMode)
	}()
	T.SetMode(T.Rule)
	T.UpdateProxies(map[string]C.Proxy{"synthetic-leaf": p}, nil)
	T.UpdateRules([]C.Rule{R.NewDomainSuffix("verstro.com", "DIRECT"), R.NewDomainSuffix("verstro.dev", "DIRECT"), R.NewDomainSuffix("verstro.io", "DIRECT")}, nil, nil)
	if !T.BeginOwnedProbe("parser", "connectivity.verstro.com", "synthetic-leaf", time.Second) {
		t.Fatal("real parsed leaf rejected")
	}
}

func TestOwnedProbeRejectsSharedTransport(t *testing.T) {
	for _, network := range []string{"grpc", "xhttp", "ws", "h2"} {
		t.Run(network, func(t *testing.T) {
			p, err := adapter.ParseProxy(map[string]any{"name": "shared", "type": "vless", "server": "192.0.2.1", "port": 443, "uuid": "00000000-0000-0000-0000-000000000001", "network": network})
			if err != nil {
				t.Fatal(err)
			}
			defer p.Close()
			oldRules, oldProxies, oldMode := T.Rules(), T.Proxies(), T.Mode()
			defer func() {
				T.EndOwnedProbe("")
				T.UpdateRules(oldRules, nil, nil)
				T.UpdateProxies(oldProxies, nil)
				T.SetMode(oldMode)
			}()
			T.SetMode(T.Rule)
			T.UpdateProxies(map[string]C.Proxy{"shared": p}, nil)
			T.UpdateRules([]C.Rule{R.NewDomainSuffix("verstro.com", "DIRECT"), R.NewDomainSuffix("verstro.dev", "DIRECT"), R.NewDomainSuffix("verstro.io", "DIRECT")}, nil, nil)
			if T.BeginOwnedProbe("transport", "connectivity.verstro.com", "shared", time.Second) {
				t.Fatal("shared or unreviewed transport accepted")
			}
		})
	}
}
