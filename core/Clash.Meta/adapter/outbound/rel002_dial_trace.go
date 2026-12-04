package outbound

import (
	"context"
	"errors"
	"fmt"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
	"io"
	"net"
	"sync"
	"sync/atomic"
	"syscall"
	"time"
)

const PrivateAndroidRel002DialStagePrefix = "[VERSTRO_REL002_STAGE v1] "

type rel002DialWindow struct {
	start, until time.Time
	remaining    atomic.Int32
}
type rel002DialTracer struct {
	mu     sync.Mutex
	closed bool
	window atomic.Pointer[rel002DialWindow]
	now    func() time.Time
	write  func(string)
}

func newRel002DialTracer(now func() time.Time, write func(string)) *rel002DialTracer {
	return &rel002DialTracer{now: now, write: write}
}

var privateRel002DialTrace = newRel002DialTracer(time.Now, func(row string) { log.Infoln("%s", row) })

// SetPrivateAndroidRel002DialDeadline is only called by the native wrapper after
// its Android + diagnostic-build + one-shot private log scope gate succeeds.
// Zero closes permanently until process restart; no config/API enables this.
func SetPrivateAndroidRel002DialDeadline(until time.Time) { privateRel002DialTrace.setDeadline(until) }
func (s *rel002DialTracer) setDeadline(until time.Time) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if until.IsZero() {
		s.closed = true
		s.window.Store(nil)
		return
	}
	if s.closed || s.window.Load() != nil {
		return
	}
	now := s.now()
	if !until.After(now) || until.Sub(now) > 10*time.Minute {
		s.closed = true
		return
	}
	w := &rel002DialWindow{start: now, until: until}
	w.remaining.Store(16)
	s.window.Store(w)
}
func (s *rel002DialTracer) record(m *C.Metadata, route, network, phase string, err error) {
	if s.window.Load() == nil {
		return
	}
	result := "returned"
	if err != nil {
		var ne net.Error
		switch {
		case errors.Is(err, context.DeadlineExceeded) || (errors.As(err, &ne) && ne.Timeout()):
			result = "timeout"
		case errors.Is(err, io.EOF):
			result = "eof"
		case errors.Is(err, syscall.ECONNREFUSED):
			result = "refused"
		case errors.Is(err, syscall.ECONNRESET):
			result = "reset"
		case errors.Is(err, net.ErrClosed):
			result = "closed"
		case errors.Is(err, errors.ErrUnsupported):
			result = "unsupported"
		default:
			result = "error"
		}
	}
	s.emit(m, route, network, phase, result)
}

func (s *rel002DialTracer) emit(m *C.Metadata, route, network, phase, result string) {
	w := s.window.Load()
	if w == nil {
		return
	}
	now := s.now()
	if now.Before(w.start) || !now.Before(w.until) || m == nil || m.NetWork != C.TCP || m.Host != "www.cloudflare.com" || m.DstPort != 443 {
		return
	}
	if route != "us-buyvm-1-reality" && route != "sgp-1-reality" {
		return
	}
	// grpc/xhttp/ws dialContext do not represent this TCP setup boundary.
	if network != "" && network != "tcp" {
		return
	}
	if phase != "tcp_connect" && phase != "stream_setup" && phase != "first_read" && phase != "first_write" {
		return
	}
	if result == "entered" && phase != "first_read" && phase != "first_write" {
		return
	}
	for {
		n := w.remaining.Load()
		if n <= 0 {
			return
		}
		if w.remaining.CompareAndSwap(n, n-1) {
			break
		}
	}
	// Close waits for entered emissions; no old write can escape its return.
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.window.Load() != w || !s.now().Before(w.until) {
		return
	}
	// Only constants/enums cross this boundary, never metadata, server address or Error().
	s.write(fmt.Sprintf("%s%s %s %s", PrivateAndroidRel002DialStagePrefix, route, phase, result))
}
