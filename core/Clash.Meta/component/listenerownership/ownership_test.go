//go:build verstro_listener_qa

package listenerownership

import (
	"context"
	"errors"
	"fmt"
	"github.com/metacubex/mihomo/component/probegeneration"
	C "github.com/metacubex/mihomo/constant"
	"io"
	"net"
	"strings"
	"syscall"
	"testing"
	"time"
)

func fixture(t *testing.T) *Listener {
	t.Helper()
	p := New(&net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 17890})
	if p == nil {
		t.Fatal("no private loopback witness")
	}
	t.Cleanup(p.Close)
	return p
}
func TestOneNonceEntersAndRecordsOnlyActualSingleHop(t *testing.T) {
	p := fixture(t)
	before := p.Snapshot()
	nonce := strings.Repeat("b", 32)
	r := p.Accept(before.Instance+":"+nonce, "dl.verstro.com:443", &net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 41414})
	if r == nil || !r.Enter() {
		t.Fatal("entry")
	}
	if !r.AllowDial() {
		t.Fatal("dial")
	}
	r.Hop(C.ProbeHop{ID: "actual-leaf", Type: C.Vless}, true)
	r.Finish()
	s := p.Snapshot()
	if s.Phase != "complete" || s.RequestHash != Hash(nonce) || s.HopHash != Hash("actual-leaf") || s.Entries != 1 {
		t.Fatalf("%+v", s)
	}
	if p.Accept(before.Instance+":"+nonce, "dl.verstro.com:443", &net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 41415}).Enter() || p.Snapshot().Phase != "ambiguous" {
		t.Fatal("duplicate not rejected")
	}
}
func TestForeignMalformedAndNonLoopbackDoNotClaim(t *testing.T) {
	for _, v := range []string{"", "x", strings.Repeat("c", 32) + ":" + strings.Repeat("b", 32)} {
		p := fixture(t)
		if p.Accept(v, "dl.verstro.com:443", &net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 1}) != nil || p.Snapshot().Phase != "unclaimed" {
			t.Fatal("foreign accepted")
		}
	}
	for _, ip := range []string{"0.0.0.0", "192.0.2.1"} {
		if New(&net.TCPAddr{IP: net.ParseIP(ip), Port: 17890}) != nil {
			t.Fatal("nonloopback listener")
		}
	}
	p := fixture(t)
	head := p.Snapshot().Instance + ":" + strings.Repeat("b", 32)
	if p.Accept(head, "evil.invalid:443", &net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 1}).Enter() {
		t.Fatal("foreign host")
	}
	if p.Accept(head, "dl.verstro.com:443", &net.TCPAddr{IP: net.ParseIP("192.0.2.1"), Port: 1}).Enter() {
		t.Fatal("foreign source")
	}
}
func TestEpochCloseExpiryAndMissingHopNeverComplete(t *testing.T) {
	for _, kind := range []string{"epoch", "close", "expiry", "missing-hop", "bad-hop", "duplicate-entry"} {
		t.Run(kind, func(t *testing.T) {
			p := fixture(t)
			r := p.Accept(p.Snapshot().Instance+":"+strings.Repeat("b", 32), "dl.verstro.com:443", &net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 1})
			if r == nil || !r.Enter() {
				t.Fatal("entry")
			}
			switch kind {
			case "epoch":
				probegeneration.Invalidate()
			case "close":
				p.Close()
			case "expiry":
				p.mu.Lock()
				p.until = time.Now().Add(-time.Second)
				p.mu.Unlock()
			case "bad-hop":
				r.Hop(C.ProbeHop{ID: "direct", Type: C.Direct}, true)
			case "duplicate-entry":
				r.Enter()
			}
			if kind != "missing-hop" && kind != "bad-hop" {
				r.AllowDial()
				r.Hop(C.ProbeHop{ID: "leaf", Type: C.Vless}, true)
			}
			r.Finish()
			if p.Snapshot().Phase == "complete" {
				t.Fatal("false completion")
			}
		})
	}
}

func TestFailedHandlerAuditSurvivesExpiryWithoutClaimingHop(t *testing.T) {
	p := fixture(t)
	r := p.Accept(p.Snapshot().Instance+":"+strings.Repeat("b", 32), Target, &net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 1})
	if !r.Enter() || !r.AllowDial() {
		t.Fatal("entry")
	}
	r.Fail("dial", context.DeadlineExceeded)
	r.Fail("context", context.Canceled)
	r.Finish()
	s := p.Snapshot()
	if !s.Finished || s.FailureStage != "dial" || s.FailureKind != "timeout" || s.Phase != "unknown" || s.HopHash != "" {
		t.Fatalf("%+v", s)
	}
	p.mu.Lock()
	p.until = time.Now().Add(-time.Second)
	p.mu.Unlock()
	expired := p.Snapshot()
	if expired.Phase != "expired" || !expired.Finished || expired.FailureStage != "dial" || expired.FailureKind != "timeout" || expired.HopHash != "" {
		t.Fatalf("%+v", expired)
	}
}

func TestFailureClassificationNeverExportsErrorOrStageText(t *testing.T) {
	for _, row := range []struct {
		err  error
		want string
	}{
		{context.Canceled, "cancelled"}, {&net.DNSError{Err: "fixture-private", Name: "fixture-private"}, "dns"},
		{syscall.ECONNREFUSED, "refused"}, {syscall.ENETUNREACH, "unreachable"}, {syscall.ECONNRESET, "reset"}, {io.EOF, "eof"}, {errors.New("fixture-private"), "other"},
	} {
		p := fixture(t)
		r := p.Accept(p.Snapshot().Instance+":"+strings.Repeat("b", 32), Target, &net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 1})
		r.Enter()
		r.AllowDial()
		r.Fail("fixture-private", row.err)
		r.Finish()
		s := p.Snapshot()
		if s.FailureStage != "handler" || s.FailureKind != row.want || !s.Finished {
			t.Fatalf("%+v", s)
		}
		if strings.Contains(fmt.Sprintf("%+v", s), "fixture-private") {
			t.Fatal("error text escaped")
		}
	}
}
