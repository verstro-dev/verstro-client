//go:build verstro_listener_qa

package mixed

import (
	"bufio"
	"fmt"
	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/component/listenerownership"
	C "github.com/metacubex/mihomo/constant"
	"io"
	"net"
	H "net/http"
	"net/netip"
	"strings"
	"testing"
	"time"
)

type headerTunnel struct{ seen chan string }

func (w headerTunnel) HandleTCPConn(c net.Conn, m *C.Metadata) {
	defer c.Close()
	r, e := H.ReadRequest(bufio.NewReader(c))
	if e != nil {
		w.seen <- "read_failed"
		return
	}
	w.seen <- r.Header.Get(listenerownership.Header)
	if strings.EqualFold(r.Header.Get("Upgrade"), "qa") {
		fmt.Fprint(c, "HTTP/1.1 101 Switching Protocols\r\nConnection: Upgrade\r\nUpgrade: qa\r\n\r\n")
	} else {
		fmt.Fprint(c, "HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok")
	}
}
func (w headerTunnel) HandleUDPPacket(C.UDPPacket, *C.Metadata) {}
func (w headerTunnel) NatTable() C.NatTable                     { return nil }
func TestPrivateHeaderNeverReachesHTTPOrUpgradeDestination(t *testing.T) {
	old := inbound.AllowedIPs()
	inbound.SetAllowedIPs([]netip.Prefix{netip.MustParsePrefix("127.0.0.0/8")})
	defer inbound.SetAllowedIPs(old)
	for _, upgrade := range []bool{false, true} {
		t.Run(fmt.Sprint(upgrade), func(t *testing.T) {
			w := headerTunnel{make(chan string, 1)}
			l, e := New("127.0.0.1:0", w)
			if e != nil {
				t.Fatal(e)
			}
			defer l.Close()
			c, e := net.DialTimeout("tcp", l.Address(), time.Second)
			if e != nil {
				t.Fatal(e)
			}
			defer c.Close()
			c.SetDeadline(time.Now().Add(3 * time.Second))
			extra := ""
			if upgrade {
				extra = "Connection: Upgrade\r\nUpgrade: qa\r\n"
			}
			fmt.Fprintf(c, "GET http://test.invalid/local HTTP/1.1\r\nHost: test.invalid\r\n%s: local-nonce-must-not-escape\r\n%s\r\n", listenerownership.Header, extra)
			r, e := H.ReadResponse(bufio.NewReader(c), nil)
			if e != nil {
				t.Fatal(e)
			}
			io.Copy(io.Discard, r.Body)
			r.Body.Close()
			select {
			case got := <-w.seen:
				if got != "" {
					t.Fatalf("diagnostic header leaked: %q", got)
				}
			case <-time.After(time.Second):
				t.Fatal("no local downstream")
			}
		})
	}
}
