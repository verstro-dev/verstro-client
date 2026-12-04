package outbound

import (
	"context"
	"crypto/x509"
	"errors"
	"io"
	"net"
	"syscall"

	tlsC "github.com/metacubex/mihomo/component/tls"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	"github.com/metacubex/mihomo/log"
)

// Fixed native events are emitted before VLESS flattens the original error.
// No runtime switch, raw error text, socket address or credentials are logged.
func transportProbeEvent(m *C.Metadata, route, network, stage string, entering bool, err error) string {
	if !features.TransportProbe || m == nil || m.NetWork != C.TCP || m.Host != "dl.verstro.com" || m.DstPort != 443 || route != "ONLY_APPROVED_SG" || (network != "" && network != "tcp") || (stage != "tcp_connect" && stage != "stream_setup") {
		return ""
	}
	result := "entered"
	if !entering {
		result = transportProbeError(err)
	}
	return "[VERSTRO_TRANSPORT_STAGE v1] " + stage + " " + result
}

func recordTransportProbe(m *C.Metadata, route, network, stage string, entering bool, err error) {
	if row := transportProbeEvent(m, route, network, stage, entering, err); row != "" {
		log.Infoln("%s", row)
	}
}

func transportProbeError(err error) string {
	var dns *net.DNSError
	var authority x509.UnknownAuthorityError
	var hostname x509.HostnameError
	var certificate x509.CertificateInvalidError
	var network net.Error
	switch {
	case err == nil:
		return "returned"
	case errors.Is(err, context.Canceled):
		return "canceled"
	case errors.Is(err, context.DeadlineExceeded):
		return "timeout"
	case errors.Is(err, tlsC.ErrRealityAuthentication):
		return "reality_auth_rejected"
	case errors.Is(err, io.EOF):
		return "eof"
	case errors.Is(err, io.ErrUnexpectedEOF):
		return "unexpected_eof"
	case errors.Is(err, net.ErrClosed):
		return "closed"
	case errors.Is(err, syscall.EACCES) || errors.Is(err, syscall.EPERM):
		return "permission"
	case errors.Is(err, syscall.ECONNREFUSED):
		return "refused"
	case errors.Is(err, syscall.ECONNRESET):
		return "reset"
	case errors.Is(err, syscall.ENETUNREACH) || errors.Is(err, syscall.EHOSTUNREACH):
		return "unreachable"
	case errors.Is(err, syscall.EPIPE):
		return "broken_pipe"
	case errors.As(err, &authority):
		return "certificate_authority"
	case errors.As(err, &hostname):
		return "certificate_hostname"
	case errors.As(err, &certificate):
		return "certificate_invalid"
	case errors.As(err, &dns):
		return "dns"
	case errors.As(err, &network) && network.Timeout():
		return "timeout"
	default:
		return "unknown"
	}
}
