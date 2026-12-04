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
	"net/netip"
	"strings"
	"testing"
	"time"
)

type witnessTunnel struct{ seen chan bool }

func (w witnessTunnel) HandleTCPConn(c net.Conn, m *C.Metadata) {
	defer c.Close()
	r := m.ListenerOwnership
	w.seen <- r != nil
	if r != nil {
		if !r.Enter() {
			return
		}
		defer r.Finish()
		if !r.AllowDial() {
			return
		}
		r.Hop(C.ProbeHop{ID: "wire-leaf", Type: C.Vless}, true)
	}
	io.Copy(c, c)
}
func (w witnessTunnel) HandleUDPPacket(C.UDPPacket, *C.Metadata) {}
func (w witnessTunnel) NatTable() C.NatTable                     { return nil }
func TestActualMixedConnectCarriesOnlyOneNonceIntoHandler(t *testing.T) {
	old := inbound.AllowedIPs()
	inbound.SetAllowedIPs([]netip.Prefix{netip.MustParsePrefix("127.0.0.0/8")})
	defer inbound.SetAllowedIPs(old)
	for _, kind := range []string{"valid", "foreign", "duplicate-header", "ordinary"} {
		t.Run(kind, func(t *testing.T) {
			w := witnessTunnel{make(chan bool, 1)}
			l, e := New("127.0.0.1:0", w)
			if e != nil {
				t.Fatal(e)
			}
			defer l.Close()
			s := l.OwnershipSnapshot()
			if s == nil || !s.Open || s.Port == 0 {
				t.Fatal("no bound listener")
			}
			c, e := net.DialTimeout("tcp", l.Address(), time.Second)
			if e != nil {
				t.Fatal(e)
			}
			defer c.Close()
			c.SetDeadline(time.Now().Add(3 * time.Second))
			nonce := strings.Repeat("b", 32)
			header := listenerownership.Header + ": " + s.Instance + ":" + nonce + "\r\n"
			if kind == "foreign" {
				header = listenerownership.Header + ": " + strings.Repeat("c", 32) + ":" + nonce + "\r\n"
			}
			if kind == "ordinary" {
				header = ""
			}
			if kind == "duplicate-header" {
				header += header
			}
			fmt.Fprintf(c, "CONNECT dl.verstro.com:443 HTTP/1.1\r\nHost: dl.verstro.com:443\r\n%s\r\n", header)
			reader := bufio.NewReader(c)
			line, _ := reader.ReadString('\n')
			if !strings.Contains(line, "200") {
				t.Fatal("CONNECT")
			}
			for {
				v, e := reader.ReadString('\n')
				if e != nil {
					t.Fatal(e)
				}
				if v == "\r\n" {
					break
				}
			}
			if kind == "duplicate-header" {
				if _, e := reader.ReadByte(); e != io.EOF {
					t.Fatal("duplicate header was not closed")
				}
				if !<-w.seen {
					t.Fatal("duplicate header fell back to ordinary path")
				}
				if l.OwnershipSnapshot().Entries != 0 {
					t.Fatal("duplicate entered")
				}
				return
			}
			fmt.Fprint(c, "qa-local")
			body := make([]byte, 8)
			if _, e := io.ReadFull(reader, body); e != nil || string(body) != "qa-local" {
				t.Fatal("local relay")
			}
			seen := <-w.seen
			if seen != (kind == "valid") {
				t.Fatal("request claim mismatch")
			}
			c.Close()
			deadline := time.Now().Add(time.Second)
			for l.OwnershipSnapshot().Phase == "hopped" && time.Now().Before(deadline) {
				time.Sleep(time.Millisecond)
			}
			post := l.OwnershipSnapshot()
			if kind == "valid" {
				if post.Phase != "complete" || post.RequestHash != listenerownership.Hash(nonce) || post.HopHash != listenerownership.Hash("wire-leaf") || post.Dials != 1 {
					t.Fatalf("%+v", post)
				}
			} else if post.Phase != "unclaimed" {
				t.Fatal("unrelated recorded")
			}
			l.Close()
			if l.OwnershipSnapshot().Open {
				t.Fatal("closed listener trusted")
			}
		})
	}
}
