package core

import (
	"encoding/json"
	"github.com/metacubex/mihomo/listener"
	"strings"
	"testing"
)

func TestTunRuntimeWireContract(t *testing.T) {
	id := strings.Repeat("a", 32)
	s := buildTunRuntimeState("darwin", true, true, id, listener.TunRuntimeState{Revision: 3, Created: true, InterfaceUp: true})
	data, err := json.Marshal(s)
	if err != nil {
		t.Fatal(err)
	}
	var m map[string]interface{}
	json.Unmarshal(data, &m)
	if len(m) != 7 || m["schema"] != "verstro.tun-runtime/v1" || m["revision"] != "3" || m["instance"] != id || m["tun_created"] != true || m["interface_up"] != true {
		t.Fatal(string(data))
	}
	for _, test := range []struct {
		platform             string
		initialized, running bool
		instance             string
	}{
		{"linux", true, true, id}, {"android", true, true, id}, {"darwin", false, true, id}, {"darwin", true, false, id}, {"darwin", true, true, ""},
	} {
		s := buildTunRuntimeState(test.platform, test.initialized, test.running, test.instance, listener.TunRuntimeState{Revision: 4, Created: true, InterfaceUp: true})
		if s.TunCreated || s.InterfaceUp {
			t.Errorf("不可确认: %+v", s)
		}
	}
}
func TestTunRuntimeEmptySnapshotIsReadOnly(t *testing.T) {
	before := listener.GetTunRuntimeState()
	s := handleGetTunRuntimeState()
	after := listener.GetTunRuntimeState()
	if before != after || s.TunCreated || s.EngineRunning || s.InterfaceUp {
		t.Fatal("只读查询改动状态或伪称运行")
	}
	if len(s.Instance) != 32 {
		t.Fatal("进程实例标识缺失")
	}
}
