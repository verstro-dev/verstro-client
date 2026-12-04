//go:build !verstro_listener_qa

package listenerownership

import (
	"net"
	"testing"
)

func TestOrdinaryBuildHasNoListenerWitness(t *testing.T) {
	if Enabled || New(&net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 17890}) != nil {
		t.Fatal("private observer enabled in ordinary artifact")
	}
}
