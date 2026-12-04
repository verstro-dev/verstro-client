package tunnel

import (
	"context"
	C "github.com/metacubex/mihomo/constant"
)

// Only a nonce-tagged private CONNECT suppresses retry. Ordinary paths are unchanged.
func dialListenerOrRetry(observer C.ListenerRequestObserver, mark probeMark, rule C.Rule, ctx context.Context, call func(context.Context) (C.Conn, error), onError func(error)) (C.Conn, error) {
	if observer == nil {
		return dialOwnedOrRetry(mark, rule, ctx, call, onError)
	}
	if ctx.Err() != nil || !observer.AllowDial() {
		return nil, context.Canceled
	}
	c, err := call(ctx)
	if err != nil && onError != nil {
		onError(err)
	}
	return c, err
}

// Unlike the macOS single-rule probe, the private listener traverses logical
// selectors. Count physical transports across all visible wrappers; never infer
// the leaf from a display name or silently choose the first physical hop.
func actualListenerProbeHop(conn C.Conn) (C.ProbeHop, bool) {
	var value any = conn
	var leaf C.ProbeHop
	physical, count := 0, 0
	seen := map[string]bool{}
	for depth := 0; depth < 16; depth++ {
		if h, ok := value.(interface{ ProbeHops() []C.ProbeHop }); ok {
			hops := h.ProbeHops()
			if len(hops) == 0 || len(hops) > 8 {
				return C.ProbeHop{}, false
			}
			for _, hop := range hops {
				count++
				if count > 8 || hop.ID == "" || seen[hop.ID] {
					return C.ProbeHop{}, false
				}
				seen[hop.ID] = true
				switch hop.Type {
				case C.Vless, C.Shadowsocks:
					// The producer also rules out dialer-proxy, SMUX and shared transports.
					if physical != 0 || count != 1 || !hop.IndependentTCP {
						return C.ProbeHop{}, false
					}
					leaf, physical = hop, 1
				case C.Selector:
					if physical != 1 {
						return C.ProbeHop{}, false
					}
				default:
					return C.ProbeHop{}, false
				}
			}
		}
		u, ok := value.(interface{ Upstream() any })
		if !ok {
			return leaf, physical == 1
		}
		value = u.Upstream()
	}
	return C.ProbeHop{}, false
}
