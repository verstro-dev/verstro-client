//go:build !verstro_listener_qa

package outbound

import "testing"

func TestOrdinaryVlessHasNoListenerMetadataMethod(t *testing.T) {
	var v any = &Vless{}
	if _, ok := v.(interface {
		ListenerDialMetadata() (string, bool, bool, bool)
	}); ok {
		t.Fatal("QA metadata method exists in ordinary build")
	}
}
