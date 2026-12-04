package core

import (
	C "github.com/metacubex/mihomo/constant"
	"net"
	"strconv"
)

// ListenerEndpoint contains copied public configuration of the selected live
// adapter, not a socket address or proof of a request's actual route.
type ListenerEndpoint struct {
	Schema                string `json:"schema"`
	AddressClass          string `json:"addressClass"`
	Port                  int    `json:"port"`
	Network               string `json:"network"`
	TLS                   bool   `json:"tls"`
	Reality               bool   `json:"reality"`
	DialerProxyConfigured bool   `json:"dialerProxyConfigured"`
}

func selectedListenerEndpoint(p C.Proxy) *ListenerEndpoint {
	if p == nil || p.Type() != C.Vless {
		return nil
	}
	public, ok := p.Adapter().(interface {
		ListenerDialMetadata() (string, bool, bool, bool)
	})
	if !ok {
		return nil
	}
	network, tls, reality, ok := public.ListenerDialMetadata()
	if !ok {
		return nil
	}
	host, rawPort, err := net.SplitHostPort(p.Addr())
	if err != nil {
		return nil
	}
	addressClass := ""
	switch host {
	case "205.185.113.173":
		addressClass = "original_us"
	case "168.144.45.134":
		addressClass = "original_sg"
	default:
		return nil
	}
	port, err := strconv.Atoi(rawPort)
	if err != nil || port < 1 || port > 65535 || strconv.Itoa(port) != rawPort {
		return nil
	}
	return &ListenerEndpoint{Schema: "verstro.selected-endpoint/v1", AddressClass: addressClass, Port: port, Network: network, TLS: tls, Reality: reality, DialerProxyConfigured: p.ProxyInfo().DialerProxy != ""}
}
