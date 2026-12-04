// Package listenerownership observes one explicitly tagged private CONNECT.
// It never exports connection tuples or indexes ordinary user connections.
package listenerownership

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"github.com/metacubex/mihomo/component/probegeneration"
	C "github.com/metacubex/mihomo/constant"
	"net"
	"os"
	"strings"
	"sync"
	"time"
)

const Header = "X-Verstro-Listener-Proof"
const Target = "dl.verstro.com:443"

type Snapshot struct {
	Schema       string `json:"schema"`
	Instance     string `json:"instance"`
	Generation   uint64 `json:"generation"`
	UID          int    `json:"uid"`
	Port         int    `json:"port"`
	Open         bool   `json:"open"`
	Phase        string `json:"phase"`
	RequestHash  string `json:"requestHash"`
	HopHash      string `json:"hopHash"`
	Entries      int    `json:"entries"`
	Dials        int    `json:"dials"`
	Finished     bool   `json:"finished"`
	FailureStage string `json:"failureStage"`
	FailureKind  string `json:"failureKind"`
}
type Listener struct {
	mu                        sync.Mutex
	instance                  string
	port                      int
	closed                    bool
	phase                     string
	epoch                     uint64
	until                     time.Time
	requestHash, hopHash      string
	entries                   int
	dials                     int
	finished                  bool
	failureStage, failureKind string
}
type receipt struct{ owner *Listener }
type rejected struct{}

func (rejected) Enter() bool          { return false }
func (rejected) AllowDial() bool      { return false }
func (rejected) Hop(C.ProbeHop, bool) {}
func (rejected) Fail(string, error)   {}
func (rejected) Finish()              {}

func Hash(s string) string { v := sha256.Sum256([]byte(s)); return hex.EncodeToString(v[:]) }
func hex32(v string) bool {
	if len(v) != 32 {
		return false
	}
	for _, c := range v {
		if !(c >= '0' && c <= '9' || c >= 'a' && c <= 'f') {
			return false
		}
	}
	return true
}

// addr comes from the successfully bound mixed TCP listener, not configuration.
func New(addr net.Addr) *Listener {
	if !Enabled {
		return nil
	}
	a, ok := addr.(*net.TCPAddr)
	if !ok || !a.IP.IsLoopback() || a.Zone != "" || a.Port < 1 || a.Port > 65535 {
		return nil
	}
	var id [16]byte
	if _, err := rand.Read(id[:]); err != nil {
		return nil
	}
	return &Listener{instance: hex.EncodeToString(id[:]), port: a.Port, phase: "unclaimed", failureStage: "none", failureKind: "none"}
}
func (p *Listener) Close() {
	if p != nil {
		p.mu.Lock()
		defer p.mu.Unlock()
		p.closed = true
	}
}
func (p *Listener) phaseLocked() string {
	if p.closed {
		return "closed"
	}
	if p.phase != "unclaimed" && p.epoch != probegeneration.Current() {
		return "stale"
	}
	if p.phase != "unclaimed" && p.phase != "complete" && !time.Now().Before(p.until) {
		return "expired"
	}
	return p.phase
}
func (p *Listener) Snapshot() *Snapshot {
	if p == nil {
		return nil
	}
	p.mu.Lock()
	defer p.mu.Unlock()
	epoch := p.epoch
	if p.phase == "unclaimed" {
		epoch = probegeneration.Current()
	}
	return &Snapshot{Schema: "verstro.listener-proof/v2", Instance: p.instance, Generation: epoch, UID: os.Getuid(), Port: p.port, Open: !p.closed, Phase: p.phaseLocked(), RequestHash: p.requestHash, HopHash: p.hopHash, Entries: p.entries, Dials: p.dials, Finished: p.finished, FailureStage: p.failureStage, FailureKind: p.failureKind}
}

// No header/foreign nonce/foreign destination changes or records normal traffic.
func (p *Listener) Accept(header, target string, remote net.Addr) C.ListenerRequestObserver {
	if p == nil {
		return nil
	}
	p.mu.Lock()
	defer p.mu.Unlock()
	if !strings.HasPrefix(header, p.instance+":") {
		return nil
	}
	if target != Target || len(header) != 65 {
		return rejected{}
	}
	parts := strings.Split(header, ":")
	if len(parts) != 2 || !hex32(parts[0]) || !hex32(parts[1]) {
		return rejected{}
	}
	a, ok := remote.(*net.TCPAddr)
	if !ok || !a.IP.IsLoopback() || a.Zone != "" || a.Port < 1 {
		return rejected{}
	}
	if p.closed || parts[0] != p.instance {
		return rejected{}
	}
	if p.phase != "unclaimed" {
		p.phase = "ambiguous"
		return rejected{}
	}
	p.phase = "accepted"
	p.epoch = probegeneration.Current()
	p.until = time.Now().Add(20 * time.Second)
	p.requestHash = Hash(parts[1])
	return &receipt{owner: p}
}

// Multiple/combined headers for this listener are private intents, never ordinary traffic.
func (p *Listener) AcceptHeaders(values []string, target string, remote net.Addr) C.ListenerRequestObserver {
	if p == nil || len(values) == 0 {
		return nil
	}
	if len(values) == 1 && !strings.Contains(values[0], ",") {
		return p.Accept(values[0], target, remote)
	}
	for _, value := range values {
		for _, part := range strings.Split(value, ",") {
			if strings.HasPrefix(strings.TrimSpace(part), p.instance+":") {
				return rejected{}
			}
		}
	}
	return nil
}
func (r *receipt) Enter() bool {
	p := r.owner
	p.mu.Lock()
	defer p.mu.Unlock()
	if p.phaseLocked() != "accepted" {
		p.phase = "ambiguous"
		return false
	}
	p.entries++
	p.phase = "entered"
	return true
}
func (r *receipt) Hop(h C.ProbeHop, valid bool) {
	p := r.owner
	p.mu.Lock()
	defer p.mu.Unlock()
	if p.phaseLocked() != "entered" || p.dials != 1 || !valid || h.ID == "" || (h.Type != C.Vless && h.Type != C.Shadowsocks) {
		p.setFailureLocked("hop", "other")
		return
	}
	p.hopHash = Hash(h.ID)
	p.phase = "hopped"
}
func (r *receipt) AllowDial() bool {
	p := r.owner
	p.mu.Lock()
	defer p.mu.Unlock()
	if p.phaseLocked() != "entered" || p.dials != 0 {
		p.phase = "ambiguous"
		return false
	}
	p.dials++
	return true
}
func (r *receipt) Finish() {
	p := r.owner
	p.mu.Lock()
	defer p.mu.Unlock()
	p.finished = true
	if p.phaseLocked() == "hopped" && p.failureStage == "none" {
		p.phase = "complete"
	} else if p.phase != "complete" {
		p.setFailureLocked("handler", "other")
	}
}

// Fail accepts only fixed stages and typed categories, never err.Error().
func (r *receipt) Fail(stage string, err error) {
	if err == nil {
		return
	}
	p := r.owner
	p.mu.Lock()
	defer p.mu.Unlock()
	if p.entries != 1 || p.phase == "complete" {
		return
	}
	switch stage {
	case "dial", "stream_setup", "context", "hop", "handler":
	default:
		stage = "handler"
	}
	p.setFailureLocked(stage, failureKind(err))
}
func (p *Listener) setFailureLocked(stage, kind string) {
	if p.failureStage == "none" {
		p.failureStage = stage
		p.failureKind = kind
	}
	p.phase = "unknown"
}
