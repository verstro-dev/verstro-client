//go:build !verstro_listener_qa

package core

import (
	"encoding/json"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	C "github.com/metacubex/mihomo/constant"
	"strings"
	"testing"
)

func TestOrdinarySelectionDoesNotEmitEndpointMetadata(t *testing.T) {
	v, e := outbound.NewVless(outbound.VlessOption{Name: "us", Server: "205.185.113.173", Port: 8443, UUID: "00000000-0000-4000-8000-000000000001"})
	if e != nil {
		t.Fatal(e)
	}
	defer v.Close()
	if selectedListenerEndpoint(adapter.NewProxy(v)) != nil {
		t.Fatal("ordinary getter enabled")
	}
	s := snapshotProxySelection(map[string]C.Proxy{"us": adapter.NewProxy(v)}, nil, "global", true)
	raw, _ := json.Marshal(s)
	if strings.Contains(string(raw), "endpoint") || strings.Contains(string(raw), "8443") || strings.Contains(string(raw), "205.185") {
		t.Fatal("ordinary JSON changed")
	}
}

func TestOrdinaryActualParsedWrapperHasNoMetadataMethod(t *testing.T) {
	leaf, e := adapter.ParseProxy(map[string]any{"type": "vless", "name": "us", "server": "205.185.113.173", "port": 8443, "uuid": "00000000-0000-4000-8000-000000000001"})
	if e != nil {
		t.Fatal(e)
	}
	defer leaf.Close()
	if _, ok := leaf.Adapter().(interface {
		ListenerDialMetadata() (string, bool, bool, bool)
	}); ok {
		t.Fatal("QA wrapper metadata exists in ordinary build")
	}
	if selectedListenerEndpoint(leaf) != nil {
		t.Fatal("ordinary parsed wrapper leaked endpoint")
	}
}
