//go:build verstro_transport_probe

package tls

import "testing"

func TestRealityPrivateRejectClosesWithoutFallback(t *testing.T) { testRealityFallback(t, false) }
