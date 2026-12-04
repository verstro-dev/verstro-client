//go:build verstro_listener_qa

package outbound

import "testing"

func TestAutoCloseListenerMetadataKeepsUnsupportedAndNilUnknown(t *testing.T) {
	for _, value := range []*autoCloseProxyAdapter{nil, {}, {ProxyAdapter: NewBase(BaseOption{})}} {
		network, tls, reality, ok := value.ListenerDialMetadata()
		if network != "" || tls || reality || ok {
			t.Fatal("unsupported wrapper invented metadata")
		}
	}
}
