//go:build verstro_listener_qa

package outbound

// ListenerDialMetadata preserves the selected adapter's QA-only read interface
// through the parser's lifetime wrapper. Unsupported adapters remain unknown.
func (p *autoCloseProxyAdapter) ListenerDialMetadata() (string, bool, bool, bool) {
	if p != nil && p.ProxyAdapter != nil {
		if source, ok := p.ProxyAdapter.(interface {
			ListenerDialMetadata() (string, bool, bool, bool)
		}); ok {
			return source.ListenerDialMetadata()
		}
	}
	return "", false, false, false
}
