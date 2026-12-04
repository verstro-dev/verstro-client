package core

import (
	"bytes"
	"encoding/json"
	"io"
	"regexp"
	"runtime"
	"strconv"
	"time"

	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/tunnel"
)

type ownedProbeRequest struct {
	Serial      string `json:"serial"`
	Op          string `json:"op"`
	Token       string `json:"token"`
	Instance    string `json:"instance"`
	Revision    string `json:"revision"`
	Scope       string `json:"scope"`
	Host        string `json:"host,omitempty"`
	Leaf        string `json:"leaf,omitempty"`
	TTL         int    `json:"ttl_ms,omitempty"`
	Source      string `json:"source,omitempty"`
	Destination string `json:"destination,omitempty"`
}
type ownedProbeResult struct {
	Schema  string `json:"schema"`
	Verdict string `json:"verdict"`
}

var ownedTokenPattern = regexp.MustCompile(`^[0-9a-f]{32}$`)
var ownedScopePattern = regexp.MustCompile(`^[0-9]{1,16}(:[0-9]{1,16}){4}$`)
var lastOwnedSerial uint64

// 进程内单调水位，不保留无限 token 历史；旧客户端进程重启序列不足则失败关闭。
func advanceOwnedSerial(serial uint64, begin bool) bool {
	if serial == 0 {
		return false
	}
	if begin {
		if serial <= lastOwnedSerial {
			return false
		}
		lastOwnedSerial = serial
		return true
	}
	if serial > lastOwnedSerial {
		lastOwnedSerial = serial
	}
	return true
}

var ownedProbeBinding *ownedProbeRequest // Guarded by configMu.

func handleOwnedProbe(data json.RawMessage) ownedProbeResult {
	result := ownedProbeResult{Schema: "verstro.owned-probe/v1", Verdict: "unknown"}
	if len(data) > 2048 {
		return result
	}
	var p ownedProbeRequest
	d := json.NewDecoder(bytes.NewReader(data))
	d.DisallowUnknownFields()
	if d.Decode(&p) != nil || d.Decode(new(any)) != io.EOF || !ownedTokenPattern.MatchString(p.Token) || !ownedScopePattern.MatchString(p.Scope) {
		return result
	}
	configMu.Lock()
	defer configMu.Unlock()
	serial, err := strconv.ParseUint(p.Serial, 10, 64)
	if err != nil || serial == 0 {
		return result
	}
	same := p.Serial != "" && ownedProbeBinding != nil && p.Token == ownedProbeBinding.Token && p.Instance == ownedProbeBinding.Instance && p.Revision == ownedProbeBinding.Revision && p.Scope == ownedProbeBinding.Scope && p.Serial == ownedProbeBinding.Serial
	if p.Op == "release" {
		advanceOwnedSerial(serial, false)
		if same {
			tunnel.EndOwnedProbe(p.Token)
			tunnel.WaitOwnedProbeDrain()
			safe := tunnel.OwnedProbeReleaseSafe(p.Token)
			ownedProbeBinding = nil
			if safe {
				result.Verdict = "released"
			}
		}
		return result
	}
	state := listener.GetTunRuntimeState()
	if runtime.GOOS != "darwin" || !isInit.Load() || !isRunning.Load() || !state.Created || !state.InterfaceUp || p.Instance != tunRuntimeInstance || p.Revision != strconv.FormatUint(state.Revision, 10) {
		if same {
			tunnel.EndOwnedProbe(p.Token)
			ownedProbeBinding = nil
		}
		return result
	}
	switch p.Op {
	case "begin":
		// Hold the same selection lock as proxy.select so a lease cannot
		// start between a selection change and its invalidation.
		selectMu.Lock()
		defer selectMu.Unlock()
		if !advanceOwnedSerial(serial, true) {
			return result
		}
		if p.TTL < 1 || p.TTL > 10000 || p.Source != "" || p.Destination != "" || len(p.Leaf) > 256 {
			return result
		}
		if tunnel.BeginOwnedProbe(p.Token, p.Host, p.Leaf, time.Duration(p.TTL)*time.Millisecond) {
			ownedProbeBinding = &p
			result.Verdict = "configured"
		}
	case "bind":
		if same && tunnel.BindOwnedProbe(p.Token, p.Source, p.Destination) {
			// Listener and config updates must be able to revoke the lease
			// while the inbound handler registers this connection.
			binding := ownedProbeBinding
			configMu.Unlock()
			ready := tunnel.AwaitOwnedProbeIngress(p.Token)
			configMu.Lock()
			if ready && ownedProbeBinding == binding && tunnel.OwnedProbeConfigured(p.Token) {
				result.Verdict = "bound"
			}
		}
	case "read":
		if same {
			result.Verdict = tunnel.ReadOwnedProbe(p.Token)
		}
	case "check":
		if same && tunnel.OwnedProbeConfigured(p.Token) {
			result.Verdict = "configured"
		}
	}
	return result
}
