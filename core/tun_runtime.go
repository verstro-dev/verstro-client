package core

import (
	"crypto/rand"
	"encoding/hex"
	"runtime"
	"strconv"

	"github.com/metacubex/mihomo/listener"
)

// 仅进程内随机代号，不是设备/账户标识，也不持久化。
var tunRuntimeInstance = func() string {
	var bytes [16]byte
	if _, err := rand.Read(bytes[:]); err != nil {
		return ""
	}
	return hex.EncodeToString(bytes[:])
}()

type tunRuntimeState struct {
	Schema        string `json:"schema"`
	Instance      string `json:"instance"`
	Revision      string `json:"revision"`
	Supported     bool   `json:"supported"`
	EngineRunning bool   `json:"engine_running"`
	TunCreated    bool   `json:"tun_created"`
	InterfaceUp   bool   `json:"interface_up"`
}

func buildTunRuntimeState(platform string, initialized, running bool, instance string, state listener.TunRuntimeState) tunRuntimeState {
	supported := platform == "darwin" && instance != ""
	engine := supported && initialized && running
	created := engine && state.Created
	return tunRuntimeState{Schema: "verstro.tun-runtime/v1", Instance: instance, Revision: strconv.FormatUint(state.Revision, 10), Supported: supported, EngineRunning: engine, TunCreated: created, InterfaceUp: created && state.InterfaceUp}
}

// 与配置/启停串行化，只读实际listener来源，绝不调用start/setup/探针。
func handleGetTunRuntimeState() tunRuntimeState {
	configMu.Lock()
	defer configMu.Unlock()
	return buildTunRuntimeState(runtime.GOOS, isInit.Load(), isRunning.Load(), tunRuntimeInstance, listener.GetTunRuntimeState())
}
