package core

import (
	"encoding/json"
	"github.com/metacubex/mihomo/common/observable"
	"github.com/metacubex/mihomo/log"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

func privateRequest(ms int, at ...time.Time) any {
	now := time.Now()
	if len(at) > 0 {
		now = at[0]
	}
	var value any
	encoded, _ := json.Marshal(map[string]any{"scope": androidRel002LogScope, "remaining_ms": ms, "deadline_unix_ms": now.UnixMilli() + int64(ms)})
	_ = json.Unmarshal(encoded, &value)
	return value
}

func TestLogSubscriptionRequestStrict(t *testing.T) {
	if ttl, ok := logSubscriptionRequest(nil); !ok || ttl != 0 {
		t.Fatal("legacy nil changed")
	}
	if ttl, ok := logSubscriptionRequest(privateRequest(599999)); !ok || ttl != 599999*time.Millisecond {
		t.Fatal("remaining window changed")
	}
	for _, input := range []string{`""`, `true`, `{"scope":"other","remaining_ms":1}`, `{"scope":"verstro.android-rel002.info/v1","remaining_ms":0}`, `{"scope":"verstro.android-rel002.info/v1","remaining_ms":600001}`, `{"scope":"verstro.android-rel002.info/v1","remaining_ms":1.5}`, `{"scope":"verstro.android-rel002.info/v1","remaining_ms":1,"extra":true}`} {
		var v any
		_ = json.Unmarshal([]byte(input), &v)
		if _, ok := logSubscriptionRequest(v); ok {
			t.Fatal("accepted invalid request", input)
		}
	}
}

func TestPrivateLogSubscriptionBypassesErrorThresholdWithoutChangingGlobal(t *testing.T) {
	old := log.Level()
	log.SetLevel(log.ERROR)
	defer log.SetLevel(old)
	events := make(chan log.Event, 4)
	m := testCoreLogSubscriptions(func(e log.Event) { events <- e })
	if !m.start(privateRequest(600000)) {
		t.Fatal("private subscription rejected")
	}
	defer m.stop(nil)
	log.Infoln("[TCP] 192.0.2.1:123 --> www.cloudflare.com:443 using GLOBAL")
	log.Warnln("[TCP] dial GLOBAL 192.0.2.1:123 --> www.cloudflare.com:443 error: EOF")
	for _, want := range []log.LogLevel{log.INFO, log.WARNING} {
		select {
		case e := <-events:
			if e.LogLevel != want {
				t.Fatal(e.LogLevel, want)
			}
		case <-time.After(time.Second):
			t.Fatal("required private event was filtered")
		}
	}
	if log.Level() != log.ERROR {
		t.Fatal("global threshold mutated")
	}
}

func TestOrdinaryLogSubscriptionStillUsesGlobalThreshold(t *testing.T) {
	sub := make(chan log.Event)
	events := make(chan log.Event, 4)
	m := testCoreLogSubscriptions(func(e log.Event) { events <- e })
	m.subscribe = func() observable.Subscription[log.Event] { return sub }
	m.unsubscribe = func(observable.Subscription[log.Event]) { close(sub) }
	m.level = func() log.LogLevel { return log.ERROR }
	m.start(nil)
	sub <- log.Event{LogLevel: log.INFO}
	sub <- log.Event{LogLevel: log.WARNING}
	sub <- log.Event{LogLevel: log.ERROR}
	select {
	case e := <-events:
		if e.LogLevel != log.ERROR {
			t.Fatal("legacy threshold changed")
		}
	case <-time.After(time.Second):
		t.Fatal("missing legacy error")
	}
	m.stop(nil)
	select {
	case <-events:
		t.Fatal("extra legacy event")
	default:
	}
}

func TestPrivateWindowIdempotentCannotExtendAndExpiredCannotReopen(t *testing.T) {
	var now atomic.Int64
	now.Store(1_000_000_000)
	m := testCoreLogSubscriptions(func(log.Event) {})
	m.now = func() time.Time { return time.Unix(0, now.Load()) }
	var expiry func()
	var scheduled time.Duration
	subscriptions := 0
	m.schedule = func(d time.Duration, f func()) func() { scheduled = d; expiry = f; return func() {} }
	m.subscribe = func() observable.Subscription[log.Event] { subscriptions++; return make(chan log.Event) }
	if !m.start(privateRequest(12000, m.now())) {
		t.Fatal("start")
	}
	first := m.current
	now.Store(1_001_000_000)
	if !m.start(privateRequest(600000, m.now())) || m.current != first || subscriptions != 1 || scheduled != 12*time.Second {
		t.Fatal("repeated start renewed window")
	}
	now.Store(13_000_000_000)
	if m.start(privateRequest(600000, m.now())) {
		t.Fatal("expired window reopened")
	}
	expiry()
	if m.start(privateRequest(600000, m.now())) {
		t.Fatal("closed window reopened")
	}
}

func TestLatePrivateTimerCannotStopOrdinarySuccessor(t *testing.T) {
	m := testCoreLogSubscriptions(func(log.Event) {})
	var expiry func()
	m.schedule = func(_ time.Duration, f func()) func() { expiry = f; return func() {} }
	m.start(privateRequest(600000))
	m.start(nil)
	next := m.current
	expiry()
	if m.current != next {
		t.Fatal("late timer stopped successor")
	}
	m.stop(nil)
}

func TestDeadlineRejectsDeliveryEvenBeforeTimerCallback(t *testing.T) {
	var now atomic.Int64
	now.Store(1_000_000_000)
	sub := make(chan log.Event)
	events := make(chan log.Event, 4)
	m := testCoreLogSubscriptions(func(e log.Event) { events <- e })
	m.now = func() time.Time { return time.Unix(0, now.Load()) }
	m.schedule = func(time.Duration, func()) func() { return func() {} }
	m.subscribe = func() observable.Subscription[log.Event] { return sub }
	m.unsubscribe = func(observable.Subscription[log.Event]) { close(sub) }
	m.start(privateRequest(1, m.now()))
	now.Store(1_001_000_000)
	sub <- log.Event{LogLevel: log.INFO}
	m.stop(nil)
	select {
	case <-events:
		t.Fatal("delivery after deadline")
	default:
	}
}

func TestConcurrentStartStopWithFullObservableBufferDoesNotDeadlock(t *testing.T) {
	input := make(chan log.Event)
	source := observable.NewObservable[log.Event](input)
	m := testCoreLogSubscriptions(func(log.Event) {})
	m.subscribe = func() observable.Subscription[log.Event] { s, _ := source.Subscribe(); return s }
	m.unsubscribe = source.UnSubscribe
	var group sync.WaitGroup
	group.Add(2)
	go func() {
		defer group.Done()
		for i := 0; i < 1000; i++ {
			input <- log.Event{LogLevel: log.INFO}
		}
		close(input)
	}()
	go func() {
		defer group.Done()
		for i := 0; i < 100; i++ {
			m.start(nil)
			m.stop(nil)
		}
	}()
	done := make(chan struct{})
	go func() { group.Wait(); close(done) }()
	select {
	case <-done:
	case <-time.After(3 * time.Second):
		t.Fatal("subscribe/stop deadlocked with observable")
	}
	m.stop(nil)
}

func TestPrivateStopFencesStartThatArrivesAfterClose(t *testing.T) {
	m := testCoreLogSubscriptions(func(log.Event) {})
	defer m.stop(nil)
	m.stopPrivate()
	if m.start(privateRequest(600000)) {
		t.Fatal("late private start reopened a closed capture")
	}
	if !m.start(nil) {
		t.Fatal("legacy normal logging was blocked")
	}
}
func TestLatePrivateStopCannotCloseOrdinarySuccessor(t *testing.T) {
	m := testCoreLogSubscriptions(func(log.Event) {})
	defer m.stop(nil)
	m.start(privateRequest(600000))
	m.start(nil)
	successor := m.current
	m.stopPrivate()
	if m.current != successor {
		t.Fatal("late private close stopped ordinary logging")
	}
}

func testCoreLogSubscriptions(emit func(log.Event)) *coreLogSubscriptions {
	manager := newCoreLogSubscriptions(emit)
	manager.allowPrivate = true
	return manager
}
func TestPrivateLogScopeDisabledByDefaultDoesNotReplaceOrdinary(t *testing.T) {
	manager := newCoreLogSubscriptions(func(log.Event) {})
	defer manager.stop(nil)
	if !manager.start(nil) {
		t.Fatal("legacy failed")
	}
	ordinary := manager.current
	if manager.start(privateRequest(600000)) {
		t.Fatal("private scope enabled without diagnostic build")
	}
	if manager.current != ordinary || manager.privateUsed {
		t.Fatal("disabled private scope changed ordinary stream")
	}
}
func TestPrivateStopWireRejectsUnknownShapes(t *testing.T) {
	if private, valid := logStopRequest(nil); private || !valid {
		t.Fatal("legacy stop changed")
	}
	if private, valid := logStopRequest(map[string]any{"scope": androidRel002LogScope}); !private || !valid {
		t.Fatal("private stop rejected")
	}
	for _, input := range []any{true, "", map[string]any{"scope": "other"}, map[string]any{"scope": androidRel002LogScope, "extra": true}} {
		if _, valid := logStopRequest(input); valid {
			t.Fatal("invalid stop accepted")
		}
	}
}

func TestPrivateDeadlineWireAcceptedAndTransportDelayDeducted(t *testing.T) {
	m := testCoreLogSubscriptions(func(log.Event) {})
	now := time.UnixMilli(1000)
	m.now = func() time.Time { return now }
	var scheduled time.Duration
	m.schedule = func(d time.Duration, _ func()) func() { scheduled = d; return func() {} }
	defer m.stop(nil)
	request := map[string]any{"scope": androidRel002LogScope, "remaining_ms": float64(1000), "deadline_unix_ms": float64(1500)}
	if !m.start(request) || scheduled != 500*time.Millisecond {
		t.Fatal("original deadline was rejected or transport delay was reset", scheduled)
	}
}

func TestPrivateDeadlineExpiresWhileWaitingForOperationsWithoutStopRPC(t *testing.T) {
	var now atomic.Int64
	now.Store(1000)
	received := make(chan struct{}, 1)
	m := testCoreLogSubscriptions(func(log.Event) { t.Error("expired event forwarded") })
	m.now = func() time.Time {
		n := now.Load()
		select {
		case received <- struct{}{}:
		default:
		}
		return time.UnixMilli(n)
	}
	request := privateRequest(100, time.UnixMilli(1000))
	m.operations.Lock()
	done := make(chan bool, 1)
	go func() { done <- m.start(request) }()
	<-received
	now.Store(1200)
	m.operations.Unlock()
	select {
	case accepted := <-done:
		if accepted || m.current != nil {
			t.Fatal("lock wait renewed original deadline")
		}
	case <-time.After(time.Second):
		t.Fatal("start blocked")
	}
}

func TestPrivateDeadlineExpiresDuringSubscribeWithFullObservable(t *testing.T) {
	var now atomic.Int64
	now.Store(1000)
	input := make(chan log.Event)
	source := observable.NewObservable[log.Event](input)
	m := testCoreLogSubscriptions(func(log.Event) { t.Error("expired subscription forwarded") })
	m.now = func() time.Time { return time.UnixMilli(now.Load()) }
	m.subscribe = func() observable.Subscription[log.Event] {
		sub, _ := source.Subscribe()
		// Fill the entire real subscriber buffer and block its producer on one more.
		for i := 0; i <= cap(sub); i++ {
			input <- log.Event{LogLevel: log.INFO}
		}
		now.Store(1200)
		return sub
	}
	m.unsubscribe = source.UnSubscribe
	done := make(chan bool, 1)
	go func() { done <- m.start(privateRequest(100, time.UnixMilli(1000))) }()
	select {
	case accepted := <-done:
		if accepted || m.current != nil {
			t.Fatal("subscribe wait renewed deadline")
		}
	case <-time.After(time.Second):
		t.Fatal("expired full-buffer unsubscribe deadlocked")
	}
	close(input)
}

func TestPrivateDeadlineAlreadyExpiredOrFutureBeyondRemainingRejected(t *testing.T) {
	m := testCoreLogSubscriptions(func(log.Event) {})
	m.now = func() time.Time { return time.UnixMilli(1000) }
	for _, deadline := range []float64{999, 1000, 1101} {
		if m.start(map[string]any{"scope": androidRel002LogScope, "remaining_ms": float64(100), "deadline_unix_ms": deadline}) {
			t.Fatal("invalid original deadline accepted", deadline)
		}
	}
	if m.current != nil {
		t.Fatal("invalid deadline created a subscription")
	}
}

func TestPrivateDialTraceSharesOriginalDeadlineAndClose(t *testing.T) {
	var windows []time.Time
	m := testCoreLogSubscriptions(func(log.Event) {})
	m.dialWindow = func(until time.Time) { windows = append(windows, until) }
	if !m.start(privateRequest(600000)) {
		t.Fatal("private start")
	}
	if len(windows) != 1 || !windows[0].Equal(m.current.deadline) {
		t.Fatal("deadline projection")
	}
	m.start(privateRequest(600000))
	if len(windows) != 1 {
		t.Fatal("idempotent start rearmed trace")
	}
	m.stopPrivate()
	if len(windows) != 2 || !windows[1].IsZero() {
		t.Fatal("trace not closed")
	}
	if m.start(privateRequest(600000)) {
		t.Fatal("late trace reopened")
	}
}

func TestOrdinaryOrDisabledLogRequestCannotArmDialTrace(t *testing.T) {
	m := newCoreLogSubscriptions(func(log.Event) {})
	n := 0
	m.dialWindow = func(time.Time) { n++ }
	m.start(nil)
	m.start(privateRequest(600000))
	m.stop(nil)
	if n != 0 {
		t.Fatal("public request armed trace")
	}
}

func TestOrdinarySubscriptionRejectsQueuedPrivateDialMarker(t *testing.T) {
	sub := make(chan log.Event)
	events := make(chan log.Event, 4)
	m := testCoreLogSubscriptions(func(e log.Event) { events <- e })
	m.subscribe = func() observable.Subscription[log.Event] { return sub }
	m.unsubscribe = func(observable.Subscription[log.Event]) { close(sub) }
	m.level = func() log.LogLevel { return log.INFO }
	m.start(nil)
	defer m.stop(nil)
	sub <- log.Event{LogLevel: log.INFO, Payload: "[VERSTRO_REL002_STAGE v1] us-buyvm-1-reality tcp_connect timeout"}
	sub <- log.Event{LogLevel: log.INFO, Payload: "ordinary"}
	select {
	case e := <-events:
		if e.Payload != "ordinary" {
			t.Fatal("private marker leaked to ordinary successor")
		}
	case <-time.After(time.Second):
		t.Fatal("ordinary event lost")
	}
}
