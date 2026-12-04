//go:build !verstro_transport_probe

package tunnel

import (
	"context"
	"errors"
	"fmt"
	"github.com/metacubex/mihomo/component/loopback"
	"github.com/metacubex/mihomo/component/resolver"
	"testing"
)

func TestRetryCompatibility(t *testing.T) {
	calls, failures := 0, 0
	got, err := retry(context.Background(), func(context.Context) (int, error) {
		calls++
		if calls < 3 {
			return 0, errors.New("synthetic failure")
		}
		return 42, nil
	}, func(error) { failures++ })
	if err != nil || got != 42 || calls != 3 || failures != 2 {
		t.Fatalf("result=%d calls=%d failures=%d", got, calls, failures)
	}
}

// The actual VLESS adapter test pins its unchanged flat display error contract.
// Exercise that same contract here without importing outbound into tunnel, which
// would create a dns -> tunnel test import cycle.
func TestOrdinaryVlessRetrySentinelCompatibility(t *testing.T) {
	for _, cause := range []error{resolver.ErrIPNotFound, resolver.ErrIPVersion, resolver.ErrIPv6Disabled, loopback.ErrReject} {
		t.Run(cause.Error(), func(t *testing.T) {
			legacy := fmt.Errorf("%s connect error: %s", "fixture.invalid:443", cause.Error())
			if shouldStopRetry(legacy) {
				t.Fatal("flat VLESS error unexpectedly became a retry sentinel")
			}
			if !shouldStopRetry(fmt.Errorf("cause: %w", cause)) {
				t.Fatal("negative control no longer distinguishes wrapped causes")
			}
			calls, failures := 0, 0
			got, err := retry(context.Background(), func(context.Context) (int, error) {
				calls++
				if calls < 3 {
					return 0, legacy
				}
				return 42, nil
			}, func(error) { failures++ })
			if err != nil || got != 42 || calls != 3 || failures != 2 {
				t.Fatalf("ordinary retry changed: result=%d calls=%d failures=%d err=%v", got, calls, failures, err)
			}
		})
	}
}
