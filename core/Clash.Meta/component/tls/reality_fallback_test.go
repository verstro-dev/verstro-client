package tls

import (
	"context"
	"crypto/ecdh"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	stdtls "crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"math/big"
	"net"
	"net/http"
	"net/http/httptest"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

var realityTestTrust sync.Once
var realityTestCertificate stdtls.Certificate

// A trusted ordinary TLS server completes the handshake but cannot authenticate
// as Reality. A wrong public key that aborts TLS earlier cannot test this branch.
func testRealityFallback(t *testing.T, wantFallback bool) {
	t.Helper()
	t.Setenv("GODEBUG", "x509usefallbackroots=1")
	realityTestTrust.Do(func() {
		key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
		if err != nil {
			t.Fatal(err)
		}
		cert := &x509.Certificate{SerialNumber: big.NewInt(1), Subject: pkix.Name{CommonName: "cover.verstro.invalid"}, DNSNames: []string{"cover.verstro.invalid"}, NotBefore: time.Now().Add(-time.Hour), NotAfter: time.Now().Add(time.Hour), IsCA: true, BasicConstraintsValid: true, KeyUsage: x509.KeyUsageCertSign | x509.KeyUsageDigitalSignature, ExtKeyUsage: []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth}}
		der, err := x509.CreateCertificate(rand.Reader, cert, cert, &key.PublicKey, key)
		if err != nil {
			t.Fatal(err)
		}
		parsed, err := x509.ParseCertificate(der)
		if err != nil {
			t.Fatal(err)
		}
		roots := x509.NewCertPool()
		roots.AddCert(parsed)
		x509.SetFallbackRoots(roots)
		realityTestCertificate = stdtls.Certificate{Certificate: [][]byte{der}, PrivateKey: key}
	})
	requests := make(chan string, 1)
	var handshakes atomic.Int32
	server := httptest.NewUnstartedServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.TLS != nil && r.TLS.HandshakeComplete {
			handshakes.Add(1)
		}
		select {
		case requests <- r.Method:
		default:
		}
		w.WriteHeader(http.StatusNoContent)
	}))
	server.EnableHTTP2 = true
	server.TLS = &stdtls.Config{Certificates: []stdtls.Certificate{realityTestCertificate}, MinVersion: stdtls.VersionTLS13}
	server.StartTLS()
	defer server.Close()
	conn, err := net.DialTimeout("tcp", server.Listener.Addr().String(), time.Second)
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()
	private, err := ecdh.X25519().GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	fp, ok := GetFingerprint("chrome")
	if !ok {
		t.Fatal("fingerprint")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	result, err := GetRealityConn(ctx, conn, fp, "cover.verstro.invalid", &RealityConfig{PublicKey: private.PublicKey()})
	if result != nil || err == nil || err.Error() != "REALITY authentication failed" {
		t.Fatalf("expected completed TLS then Reality rejection, result=%t error=%v", result != nil, err)
	}
	if wantFallback {
		select {
		case method := <-requests:
			if method != "GET" || handshakes.Load() != 1 {
				t.Fatal("fallback did not follow TLS")
			}
		case <-time.After(2 * time.Second):
			t.Fatal("default fallback missing")
		}
	} else {
		select {
		case <-requests:
			t.Fatal("private build sent camouflage HTTP request")
		case <-time.After(150 * time.Millisecond):
		}
		if _, err := conn.Write([]byte{0}); err == nil {
			t.Fatal("private rejected connection not closed")
		}
	}
}
