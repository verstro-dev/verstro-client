//go:build !cgo && !android

package core

import (
	"encoding/json"
	"testing"
	"time"

	"github.com/metacubex/mihomo/listener"
)

func dispatchCapturedFrame(t *testing.T, call *MethodCall) []byte {
	t.Helper()
	return captureSingleFrame(t, func() {
		replied := make(chan struct{})
		dispatchMethodCall(call, func(data []byte) {
			send(data)
			close(replied)
		})
		select {
		case <-replied:
		case <-time.After(time.Second):
			t.Fatal("method dispatch did not reply")
		}
	})
}

func TestTunRuntimeActionDispatch(t *testing.T) {
	before := listener.GetTunRuntimeState()
	call := &MethodCall{ID: "synthetic-query", Method: coreTunRuntimeMethod}
	frame := dispatchCapturedFrame(t, call)
	var result struct {
		ID     string          `json:"id"`
		Error  *MethodError    `json:"error"`
		Result tunRuntimeState `json:"result"`
	}
	if err := json.Unmarshal(frame, &result); err != nil {
		t.Fatal(err)
	}
	if result.ID != call.ID || result.Error != nil || result.Result.Schema != "verstro.tun-runtime/v1" {
		t.Fatalf("RPC分发/帧合同不匹配: %s", frame)
	}
	if listener.GetTunRuntimeState() != before || result.Result.EngineRunning || result.Result.TunCreated || result.Result.InterfaceUp {
		t.Fatal("RPC查询改动listener或无核心仍宣称TUN运行")
	}
}

func TestOwnedProbeActionDispatch(t *testing.T) {
	call := &MethodCall{ID: "synthetic-owned-probe", Method: probeOwnedMethod, Arguments: json.RawMessage(`{}`)}
	frame := dispatchCapturedFrame(t, call)
	var result struct {
		ID     string           `json:"id"`
		Error  *MethodError     `json:"error"`
		Result ownedProbeResult `json:"result"`
	}
	if json.Unmarshal(frame, &result) != nil || result.ID != call.ID || result.Error != nil || result.Result.Verdict != "unknown" || result.Result.Schema != "verstro.owned-probe/v1" {
		t.Fatalf("wrong bounded response: %s", frame)
	}
}
