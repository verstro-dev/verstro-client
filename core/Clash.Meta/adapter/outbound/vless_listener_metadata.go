//go:build verstro_listener_qa

package outbound

// ListenerDialMetadata copies public configuration flags without dialing. It is
// absent from ordinary builds and never returns keys, names, paths or headers.
func (v *Vless) ListenerDialMetadata() (network string, tls, reality, ok bool) {
	if v == nil || v.option == nil {
		return "", false, false, false
	}
	network = v.option.Network
	if network == "" {
		network = "tcp"
	}
	switch network {
	case "tcp", "ws", "http", "h2", "grpc", "xhttp":
		return network, v.option.TLS, v.realityConfig != nil, true
	default:
		return "", false, false, false
	}
}
