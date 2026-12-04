//go:build !verstro_transport_probe

package tls

import "testing"

func TestRealityDefaultFallbackCompatibility(t *testing.T) { testRealityFallback(t, true) }
