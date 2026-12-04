//go:build !verstro_transport_probe

package features

// TransportProbe restricts private measurement builds. Never enable for releases.
const TransportProbe = false
