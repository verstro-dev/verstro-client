package outbound

import (
	"net"
	"sync"

	"github.com/metacubex/mihomo/common/buf"
	N "github.com/metacubex/mihomo/common/net"
	C "github.com/metacubex/mihomo/constant"
)

// observeConn is identity-preserving outside the existing one-shot private
// diagnostic scope. No payload, metadata pointer or error text is retained.
func (s *rel002DialTracer) observeConn(c net.Conn, m *C.Metadata, route, network string) net.Conn {
	w := s.window.Load()
	if w == nil || m == nil {
		return c
	}
	now := s.now()
	if now.Before(w.start) || !now.Before(w.until) || w.remaining.Load() <= 0 ||
		m.NetWork != C.TCP || m.Host != "www.cloudflare.com" || m.DstPort != 443 ||
		(route != "us-buyvm-1-reality" && route != "sgp-1-reality") ||
		(network != "" && network != "tcp") {
		return c
	}
	return &rel002IOConn{ExtendedConn: N.NewExtendedConn(c), trace: s,
		metadata: C.Metadata{NetWork: C.TCP, Host: "www.cloudflare.com", DstPort: 443}, route: route, network: network}
}

// entered/returned describe the first nonempty I/O call, never TLS or HTTP
// success. Keep both ordinary and extended-buffer copy paths observable.
type rel002IOConn struct {
	N.ExtendedConn
	trace               *rel002DialTracer
	metadata            C.Metadata
	route, network      string
	readOnce, writeOnce sync.Once
}

// Mark entry before calling the original connection so a blocked first I/O
// remains distinguishable from an unentered call. Only its owning call emits
// completion; concurrent later calls never steal the first result.
func (c *rel002IOConn) begin(phase string, nonempty bool, once *sync.Once) bool {
	first := false
	if nonempty {
		once.Do(func() { first = true; c.trace.emit(&c.metadata, c.route, c.network, phase, "entered") })
	}
	return first
}
func (c *rel002IOConn) finish(phase string, first bool, err error) {
	if first {
		c.trace.record(&c.metadata, c.route, c.network, phase, err)
	}
}
func (c *rel002IOConn) Read(p []byte) (n int, err error) {
	first := c.begin("first_read", len(p) > 0, &c.readOnce)
	n, err = c.ExtendedConn.Read(p)
	c.finish("first_read", first, err)
	return
}
func (c *rel002IOConn) Write(p []byte) (n int, err error) {
	first := c.begin("first_write", len(p) > 0, &c.writeOnce)
	n, err = c.ExtendedConn.Write(p)
	c.finish("first_write", first, err)
	return
}
func (c *rel002IOConn) ReadBuffer(b *buf.Buffer) (err error) {
	first := c.begin("first_read", b.FreeLen() > 0, &c.readOnce)
	err = c.ExtendedConn.ReadBuffer(b)
	c.finish("first_read", first, err)
	return
}
func (c *rel002IOConn) WriteBuffer(b *buf.Buffer) (err error) {
	first := c.begin("first_write", b.Len() > 0, &c.writeOnce)
	err = c.ExtendedConn.WriteBuffer(b)
	c.finish("first_write", first, err)
	return
}
func (c *rel002IOConn) Upstream() any           { return c.ExtendedConn }
func (c *rel002IOConn) ReaderReplaceable() bool { return false }
func (c *rel002IOConn) WriterReplaceable() bool { return false }
func (c *rel002IOConn) NeedHandshake() bool     { return N.NeedHandshake(c.ExtendedConn) }
