//go:build verstro_transport_probe

package tunnel

import (
	"context"
	"errors"
	"testing"
)

func TestTransportProbeRetrySingleAttempt(t *testing.T) {
	calls, failures := 0, 0
	sentinel := errors.New("synthetic failure")
	_, err := retry(context.Background(), func(context.Context) (int, error) { calls++; return 0, sentinel }, func(error) { failures++ })
	if err != sentinel || calls != 1 || failures != 1 {
		t.Fatalf("calls=%d failures=%d same_error=%t", calls, failures, err == sentinel)
	}
}

func TestTransportProbeRetryHonorsCancellationBeforeCall(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	cancel()
	calls, failures := 0, 0
	_, err := retry(ctx, func(context.Context) (int, error) { calls++; return 1, nil }, func(error) { failures++ })
	if !errors.Is(err, context.Canceled) || calls != 0 || failures != 0 {
		t.Fatalf("calls=%d failures=%d canceled=%t", calls, failures, errors.Is(err, context.Canceled))
	}
}
