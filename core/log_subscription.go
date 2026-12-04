package core

import (
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/common/observable"
	"github.com/metacubex/mihomo/log"
	"strings"
	"sync"
	"time"
)

const androidRel002LogScope = "verstro.android-rel002.info/v1"

// Set only for the isolated Android diagnostic native build.
var androidRel002DiagnosticBuild string

func logSubscriptionRequest(data any) (time.Duration, bool) {
	if data == nil {
		return 0, true
	}
	fields, ok := data.(map[string]any)
	if !ok || len(fields) != 3 || fields["scope"] != androidRel002LogScope {
		return 0, false
	}
	ms, ok := fields["remaining_ms"].(float64)
	if !ok || ms < 1 || ms > 600000 || ms != float64(int64(ms)) {
		return 0, false
	}
	deadline, ok := fields["deadline_unix_ms"].(float64)
	if !ok || deadline < 1 || deadline > 9007199254740991 || deadline != float64(int64(deadline)) {
		return 0, false
	}
	return time.Duration(ms) * time.Millisecond, true
}

type coreLogSession struct {
	sub      observable.Subscription[log.Event]
	private  bool
	deadline time.Time
	cancel   func()
}

type coreLogSubscriptions struct {
	operations   sync.Mutex
	mu           sync.Mutex
	current      *coreLogSession
	privateUsed  bool
	allowPrivate bool
	now          func() time.Time
	schedule     func(time.Duration, func()) func()
	subscribe    func() observable.Subscription[log.Event]
	unsubscribe  func(observable.Subscription[log.Event])
	level        func() log.LogLevel
	emit         func(log.Event)
	dialWindow   func(time.Time)
}

func newCoreLogSubscriptions(emit func(log.Event)) *coreLogSubscriptions {
	return &coreLogSubscriptions{
		now:       time.Now,
		schedule:  func(d time.Duration, f func()) func() { timer := time.AfterFunc(d, f); return func() { timer.Stop() } },
		subscribe: log.Subscribe, unsubscribe: log.UnSubscribe, level: log.Level, emit: emit, dialWindow: outbound.SetPrivateAndroidRel002DialDeadline,
	}
}

func (m *coreLogSubscriptions) start(data any) bool {
	received := m.now()
	duration, valid := logSubscriptionRequest(data)
	if !valid {
		return false
	}
	private := duration > 0
	if private && !m.allowPrivate {
		return false
	}
	var deadline time.Time
	if private {
		// Project the caller's fixed same-device wall deadline onto Go's
		// monotonic clock before waiting on locks or the observable.
		wall := time.UnixMilli(int64(data.(map[string]any)["deadline_unix_ms"].(float64)))
		remaining := wall.Sub(received)
		if remaining <= 0 || remaining > duration {
			return false
		}
		deadline = received.Add(remaining)
	}
	m.operations.Lock()
	defer m.operations.Unlock()
	m.mu.Lock()
	if private && !m.now().Before(deadline) {
		m.privateUsed = true
		m.mu.Unlock()
		return false
	}
	if private && m.privateUsed {
		active := m.current != nil && m.current.private && m.now().Before(m.current.deadline)
		m.mu.Unlock()
		return active // Idempotent only; never extends or reopens the first window.
	}
	m.mu.Unlock()
	m.stopCurrent(nil)
	session := &coreLogSession{sub: m.subscribe(), private: private, deadline: deadline}
	if session.sub == nil {
		return false
	}
	// An expired observable must also be drained before UnSubscribe can
	// acquire its producer lock. Inactive sessions never forward events.
	go m.forward(session)
	m.mu.Lock()
	if private {
		m.privateUsed = true
		remaining := deadline.Sub(m.now())
		if remaining <= 0 {
			m.mu.Unlock()
			m.unsubscribe(session.sub)
			return false
		}
		session.cancel = m.schedule(remaining, func() { m.stop(session) })
	}
	m.current = session
	m.mu.Unlock()
	if private && m.dialWindow != nil {
		m.dialWindow(deadline)
	}
	return true
}

// operations serializes changes. Do not hold mu while unsubscribing: the
// observable may hold its own lock while waiting for our buffered drain.
func (m *coreLogSubscriptions) stopCurrent(expected *coreLogSession) {
	m.mu.Lock()
	old := m.current
	if old == nil || (expected != nil && old != expected) {
		m.mu.Unlock()
		return
	}
	m.current = nil
	if old.cancel != nil {
		old.cancel()
	}
	m.mu.Unlock()
	if old.private && m.dialWindow != nil {
		m.dialWindow(time.Time{})
	}
	m.unsubscribe(old.sub)
}

func (m *coreLogSubscriptions) stop(expected *coreLogSession) {
	m.operations.Lock()
	defer m.operations.Unlock()
	m.stopCurrent(expected)
}

func (m *coreLogSubscriptions) forward(session *coreLogSession) {
	// Keep draining until UnSubscribe closes this channel, including queued
	// events after stop. They must not be forwarded to a later subscriber.
	for event := range session.sub {
		m.mu.Lock()
		active := m.current == session && (!session.private || m.now().Before(session.deadline))
		// A log bus handoff may outlive unsubscribe. Ordinary successors never
		// receive a queued private stage marker, regardless of their threshold.
		active = active && (session.private || !strings.HasPrefix(event.Payload, outbound.PrivateAndroidRel002DialStagePrefix))
		if active {
			minimum := log.INFO
			if !session.private {
				minimum = m.level()
			}
			if event.LogLevel >= minimum {
				m.emit(event)
			}
		}
		m.mu.Unlock()
	}
}

func (m *coreLogSubscriptions) stopPrivate() {
	m.operations.Lock()
	defer m.operations.Unlock()
	m.mu.Lock()
	m.privateUsed = true // Also fences a start RPC that arrives after Dart closed.
	current := m.current
	m.mu.Unlock()
	if current != nil && current.private {
		m.stopCurrent(current)
	}
}

func logStopRequest(data any) (bool, bool) {
	if data == nil {
		return false, true
	}
	fields, ok := data.(map[string]any)
	if !ok || len(fields) != 1 {
		return false, false
	}
	scope, ok := fields["scope"].(string)
	return ok && scope == androidRel002LogScope, ok && scope == androidRel002LogScope
}
