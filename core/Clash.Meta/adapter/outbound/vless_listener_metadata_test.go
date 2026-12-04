//go:build verstro_listener_qa

package outbound

import (
	"encoding/json"
	"strings"
	"testing"
)

func TestListenerDialMetadataCopiesOnlyEnumsAndFlags(t *testing.T) {
	v, err := NewVless(VlessOption{Name: "fixture", Server: "205.185.113.173", Port: 8443, UUID: "00000000-0000-4000-8000-000000000001", ServerName: "private-fixture.invalid"})
	if err != nil {
		t.Fatal(err)
	}
	defer v.Close()
	network, tls, reality, ok := v.ListenerDialMetadata()
	if !ok || network != "tcp" || tls || reality {
		t.Fatal(network, tls, reality, ok)
	}
	raw, _ := json.Marshal([]any{network, tls, reality, ok})
	if strings.Contains(string(raw), "private-fixture") || strings.Contains(string(raw), "00000000") {
		t.Fatal("private data escaped")
	}
	for _, value := range []string{"tcp", "ws", "http", "h2", "grpc", "xhttp", "invalid", "tcp:secret"} {
		v.option.Network = value
		got, _, _, valid := v.ListenerDialMetadata()
		want := value != "invalid" && value != "tcp:secret"
		if valid != want || (valid && got != value) {
			t.Fatal(value, got, valid)
		}
	}
	var missing *Vless
	if _, _, _, ok := missing.ListenerDialMetadata(); ok {
		t.Fatal("nil method accepted")
	}
}
