package constant

// ProbeHop 只供内部逐连接核验，不加入连接 JSON 或日志。
type ProbeHop struct {
	ID   string
	Type AdapterType
	// Set by the actual outbound producer only for an exclusive, direct TCP transport.
	IndependentTCP bool
}

// Private mixed-listener observation; absent for ordinary connections.
type ListenerRequestObserver interface {
	Enter() bool
	AllowDial() bool
	Hop(ProbeHop, bool)
	Fail(stage string, err error)
	Finish()
}
