package listener

import (
	"github.com/metacubex/mihomo/component/probegeneration"
	C "github.com/metacubex/mihomo/constant"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/listener/sing_tun"
	T "github.com/metacubex/mihomo/tunnel"
	"net"
)

// 只公开当前owner与内核接口观察，不返回配置、接口名、IP或日志文本。
type TunRuntimeState struct {
	Revision    uint64
	Created     bool
	InterfaceUp bool
}
type runtimeTunListener interface {
	Config() LC.Tun
	Address() string
	InterfaceName() string
	OnReload()
	Close() error
}

var newTunListener = func(c LC.Tun, t C.Tunnel) (runtimeTunListener, error) {
	l, err := sing_tun.New(c, t)
	if err != nil {
		return nil, err
	}
	return l, nil
}
var lookupTunInterface = net.InterfaceByName
var tunRevision uint64

// 在tunMux内调用；溢出后固定为最大值，getter不再出具肯定事实。
func advanceTunRevision() {
	T.EndOwnedProbe("")
	probegeneration.InvalidateTun()
	if tunRevision < ^uint64(0) {
		tunRevision++
	}
}

func GetTunRuntimeState() TunRuntimeState {
	tunMux.Lock()
	defer tunMux.Unlock()
	s := TunRuntimeState{Revision: tunRevision}
	if tunRevision == ^uint64(0) || tunLister == nil {
		return s
	}
	s.Created = true
	iface, err := lookupTunInterface(tunLister.InterfaceName())
	s.InterfaceUp = err == nil && iface != nil && iface.Flags&net.FlagUp != 0
	return s
}

func stampProbeOwner(l runtimeTunListener) {
	if owner, ok := l.(interface{ SetProbeGeneration(uint64) }); ok {
		owner.SetProbeGeneration(probegeneration.TunCurrent())
	}
}
