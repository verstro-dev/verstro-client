package tunnel

import (
	"context"
	"github.com/metacubex/mihomo/component/probegeneration"
	C "github.com/metacubex/mihomo/constant"
	R "github.com/metacubex/mihomo/rules/common"
	"net"
	"net/netip"
	"strings"
	"sync"
	"time"
)

// 仅拥有精确规则的 live 连接进入本索引，禁止 Range/Snapshot/JSON 导出。
// 原始 tuple 在任何 fake-IP、嗅探、hosts 改写之前按值冻结。
type probeKey struct{ src, dst netip.AddrPort }
type probeRecord struct {
	matched   bool
	duplicate bool
}
type ownedProbeLease struct {
	token, host, leafID string
	leafType            C.AdapterType
	rule                C.Rule
	epoch               uint64
	tunEpoch            uint64
	ctx                 context.Context
	cancel              context.CancelFunc
	pending             int
	observers           int
	ingressMatches      int
	bindReady           chan struct{}
	ingressAck          chan struct{}
	drained             chan struct{}
	retired             bool
	ambiguous           map[probeKey]bool
	saturated           bool
	until               time.Time
	timer               *time.Timer
	bound               *probeKey
	receipt             *probeRecord
	live                map[probeKey]*probeRecord
}
type probeMark struct {
	lease       *ownedProbeLease
	key         probeKey
	ctx         context.Context
	cancel      context.CancelFunc
	dialUnowned *bool // 仅在 ownedProbeMu 下访问；记录本handler是否已走未审核路径。
}

// Ordinary TCP needs room for retransmission plus TLS setup; UDP and probe leases keep their own budgets.
const ordinaryTCPSetupTimeout = 15 * time.Second

var ownedProbeMu sync.Mutex
var ownedProbe *ownedProbeLease
var ownedDraining *ownedProbeLease

func validOwned(p *ownedProbeLease) bool {
	return p != nil && p == ownedProbe && time.Now().Before(p.until) && p.epoch == probegeneration.Current()
}

// 只有最终规则前三条完整保留控制面 DIRECT、无精确同名用户规则，才插入租约。
// 故意拒绝未知前缀而非重排/删除用户规则；global/direct 不做任何修改。
func BeginOwnedProbe(token, host, leaf string, ttl time.Duration) bool {
	configMux.Lock()
	defer configMux.Unlock()
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	if ownedDraining != nil {
		select {
		case <-ownedDraining.drained:
			ownedDraining = nil
		default:
			return false
		}
	}
	if ownedProbe != nil || mode != Rule || token == "" || len(token) > 512 || ttl <= 0 || ttl > 10*time.Second || host != "connectivity.verstro.com" {
		return false
	}
	if len(rules) < 3 {
		return false
	}
	domains := map[string]bool{"verstro.com": false, "verstro.dev": false, "verstro.io": false}
	for _, r := range rules[:3] {
		if r.RuleType() != C.DomainSuffix || r.Adapter() != "DIRECT" {
			return false
		}
		if seen, ok := domains[r.Payload()]; !ok || seen {
			return false
		}
		domains[r.Payload()] = true
	}
	for _, r := range rules {
		if r.RuleType() == C.Domain && strings.EqualFold(r.Payload(), host) {
			return false
		}
	}
	p := proxies[leaf]
	if p == nil || (p.Type() != C.Vless && p.Type() != C.Shadowsocks) {
		return false
	}
	info := p.ProxyInfo()
	if info.DialerProxy != "" || info.SMUX || info.TFO || info.MPTCP {
		return false
	}
	capability, ok := p.Adapter().(interface{ OwnedProbeExclusive() bool })
	if !ok || !capability.OwnedProbeExclusive() {
		return false
	}
	id, ok := p.Adapter().(interface{ Id() string })
	if !ok || id.Id() == "" {
		return false
	}
	r := R.NewDomain(host, leaf)
	q := &ownedProbeLease{token: token, host: host, leafID: id.Id(), leafType: p.Type(), rule: r, epoch: probegeneration.Current(), until: time.Now().Add(ttl), live: make(map[probeKey]*probeRecord)}
	q.tunEpoch = probegeneration.TunCurrent()
	q.ctx, q.cancel = context.WithDeadline(context.Background(), q.until)
	q.drained = make(chan struct{})
	q.bindReady = make(chan struct{})
	q.ingressAck = make(chan struct{})
	q.ambiguous = make(map[probeKey]bool)
	rules = append([]C.Rule{r}, rules...)
	ownedProbe = q
	q.timer = time.AfterFunc(ttl, func() { endOwnedProbeLease(q) })
	return true
}
func removeOwnedLocked(p *ownedProbeLease) {
	if p == nil || ownedProbe != p {
		return
	}
	p.timer.Stop()
	p.retired = true
	p.cancel()
	ownedDraining = p
	if p.pending == 0 {
		close(p.drained)
	}
	ownedProbe = nil
	kept := make([]C.Rule, 0, len(rules))
	for _, r := range rules {
		if r != p.rule {
			kept = append(kept, r)
		}
	}
	rules = kept
	p.live = nil
	p.ambiguous = nil
	// 保留本轮唯一绑定键供已进入嗅探的旧 handler 拒绝回落；不跨租约导出。
	p.receipt = nil
}
func endOwnedProbeLease(p *ownedProbeLease) {
	configMux.Lock()
	defer configMux.Unlock()
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	removeOwnedLocked(p)
}
func EndOwnedProbe(token string) {
	configMux.Lock()
	defer configMux.Unlock()
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	if ownedProbe != nil && (token == "" || ownedProbe.token == token) {
		removeOwnedLocked(ownedProbe)
	}
}
func invalidateOwnedLocked() {
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	removeOwnedLocked(ownedProbe)
	probegeneration.Invalidate()
}
func OwnedProbeConfigured(token string) bool {
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	return validOwned(ownedProbe) && ownedProbe.token == token
}
func parseProbeKey(src, dst string) (probeKey, bool) {
	s, e := netip.ParseAddrPort(src)
	if e != nil {
		return probeKey{}, false
	}
	d, e := netip.ParseAddrPort(dst)
	if e != nil || s.Port() == 0 || d.Port() != 443 || s.Addr().IsUnspecified() || d.Addr().IsUnspecified() || s.Addr().Is4() != d.Addr().Is4() || s.Addr().Is4In6() || d.Addr().Is4In6() || s.Addr().Zone() != "" || d.Addr().Zone() != "" {
		return probeKey{}, false
	}
	return probeKey{s, d}, true
}
func BindOwnedProbe(token, src, dst string) bool {
	k, ok := parseProbeKey(src, dst)
	if !ok {
		return false
	}
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	p := ownedProbe
	if !validOwned(p) || p.token != token || p.bound != nil {
		return false
	}
	p.bound = &k
	close(p.bindReady)
	p.receipt = p.live[k]
	return true
}
func ReadOwnedProbe(token string) string {
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	p := ownedProbe
	if validOwned(p) && p.token == token && p.receipt != nil && p.receipt.matched && !p.receipt.duplicate && !p.saturated {
		return "matched"
	}
	return "unknown"
}
func captureOwnedProbe(m *C.Metadata) probeMark {
	if m.Type != C.TUN || m.NetWork != C.TCP || m.ProbeGeneration == 0 || m.ProbeGeneration != probegeneration.TunCurrent() {
		return probeMark{}
	}
	s, ok := m.RawSrcAddr.(*net.TCPAddr)
	if !ok {
		return probeMark{}
	}
	d, ok := m.RawDstAddr.(*net.TCPAddr)
	if !ok {
		return probeMark{}
	}
	k, ok := parseProbeKey(s.String(), d.String())
	if !ok {
		return probeMark{}
	}
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	if !validOwned(ownedProbe) || m.ProbeGeneration != ownedProbe.tunEpoch {
		return probeMark{}
	}
	ctx, cancel := context.WithCancel(context.Background())
	return probeMark{lease: ownedProbe, key: k, ctx: ctx, cancel: cancel, dialUnowned: new(bool)}
}
func actualProbeHop(conn C.Conn) (C.ProbeHop, bool) {
	var value any = conn
	for i := 0; i < 8; i++ {
		if h, ok := value.(interface{ ProbeHops() []C.ProbeHop }); ok {
			hops := h.ProbeHops()
			if len(hops) == 1 {
				return hops[0], true
			}
			return C.ProbeHop{}, false
		}
		u, ok := value.(interface{ Upstream() any })
		if !ok {
			return C.ProbeHop{}, false
		}
		value = u.Upstream()
	}
	return C.ProbeHop{}, false
}
func recordOwnedProbe(mark probeMark, rule C.Rule, conn C.Conn) func() {
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	p := mark.lease
	if !validOwned(p) || rule != p.rule {
		return func() {}
	}
	hop, ok := actualProbeHop(conn)
	r := &probeRecord{matched: ok && hop.ID == p.leafID && hop.Type == p.leafType}
	if old := p.live[mark.key]; old != nil {
		if len(p.ambiguous) >= 32 {
			p.saturated = true
		} else {
			p.ambiguous[mark.key] = true
		}
		old.duplicate = true
		r.duplicate = true
	}
	if p.bound != nil && *p.bound == mark.key && p.receipt != nil {
		p.receipt.duplicate = true
		r.duplicate = true
	}
	if len(p.live) >= 32 {
		p.saturated = true
		if p.receipt != nil {
			p.receipt.duplicate = true
		}
		return func() {}
	}
	if p.ambiguous[mark.key] {
		r.duplicate = true
	}
	p.live[mark.key] = r
	if p.bound != nil && *p.bound == mark.key {
		p.receipt = r
	}
	return func() {
		ownedProbeMu.Lock()
		defer ownedProbeMu.Unlock()
		if p.live[mark.key] == r {
			delete(p.live, mark.key)
		}
	}
}

// 在同一锁区间裁决本轮归属/撤销并返回精确规则，不让专用旧 flow 落入 process lookup。
func resolveTCPMetadata(mark probeMark, m *C.Metadata) (C.Proxy, C.Rule, error) {
	p, r, handled, err := resolveOwnedProbe(mark, m)
	if handled {
		return p, r, err
	}
	return resolveMetadata(m)
}
func resolveOwnedProbe(mark probeMark, m *C.Metadata) (C.Proxy, C.Rule, bool, error) {
	configMux.RLock()
	defer configMux.RUnlock()
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	p := mark.lease
	if p == nil || (!boundProbe(p, mark.key) && (p.bound != nil || m.RuleHost() != p.host)) {
		return nil, nil, false, nil
	}
	if !validOwned(p) || mode != Rule || m.Type != C.TUN || m.NetWork != C.TCP || m.DstPort != 443 || m.RuleHost() != p.host || m.SpecialProxy != "" || m.SpecialRules != "" {
		return nil, nil, true, context.Canceled
	}
	return proxies[p.rule.Adapter()], p.rule, true, nil
}
func isOwnedProbeSocket(mark probeMark, rule C.Rule) bool {
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	p := mark.lease
	return validOwned(p) && rule == p.rule && p.bound != nil && *p.bound == mark.key
}

// 撤销会关闭本轮入站并取消远端 dial；新轮必须等待真实处理函数退出。
func ownedProbeDial(mark probeMark, rule C.Rule, inbound net.Conn) (context.Context, func()) {
	ownedProbeMu.Lock()
	p := mark.lease
	// 仅精确例外的 dial 等待绑定分类；不等待 TLS/tracker，非命中不领取租约 ctx。
	if validOwned(p) && rule == p.rule && p.bound == nil {
		ownedProbeMu.Unlock()
		select {
		case <-p.bindReady:
		case <-p.ctx.Done():
		}
		ownedProbeMu.Lock()
	}
	if !boundProbe(p, mark.key) || !validOwned(p) || rule != p.rule {
		stale := boundProbe(p, mark.key) || (p != nil && rule == p.rule && p.bound == nil && !validOwned(p))
		if !stale && mark.dialUnowned != nil {
			*mark.dialUnowned = true
		}
		ownedProbeMu.Unlock()
		parent := mark.ctx
		if parent == nil {
			parent = context.Background()
		}
		ctx, cancel := context.WithTimeout(parent, ordinaryTCPSetupTimeout)
		if stale {
			cancel()
		}
		return ctx, cancel
	}
	p.pending++
	ctx := p.ctx
	ownedProbeMu.Unlock()
	ended := make(chan struct{})
	stop := context.AfterFunc(ctx, func() { _ = inbound.Close(); close(ended) })
	var once sync.Once
	return ctx, func() {
		once.Do(func() {
			if !stop() {
				<-ended
			}
			ownedProbeMu.Lock()
			defer ownedProbeMu.Unlock()
			p.pending--
			if p.retired && p.pending == 0 {
				close(p.drained)
			}
		})
	}
}

// release RPC 可等待物理收口；配置撤销本身不持锁等待，Begin 同样受 drained 门约束。
func WaitOwnedProbeDrain() {
	ownedProbeMu.Lock()
	p := ownedDraining
	ownedProbeMu.Unlock()
	if p != nil {
		<-p.drained
	}
}

func dialOwnedOrRetry(mark probeMark, rule C.Rule, ctx context.Context, call func(context.Context) (C.Conn, error), onError func(error)) (C.Conn, error) {
	// 普通 retry 会先执行 call 再看取消；旧绑定即使规则已移除也不得进入它。
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	if !isBoundProbeSocket(mark) {
		guarded := func(c context.Context) (C.Conn, error) {
			if err := c.Err(); err != nil {
				return nil, err
			}
			return call(c)
		}
		return retry(ctx, guarded, onError)
	}
	c, err := call(ctx)
	if err != nil && onError != nil {
		onError(err)
	}
	return c, err
}

// bind 只等嗅探前的入站登记，不等 TLS 字节、远端 dial 或 tracker。
func AwaitOwnedProbeIngress(token string) bool {
	ownedProbeMu.Lock()
	p := ownedProbe
	if !validOwned(p) || p.token != token || p.bound == nil {
		ownedProbeMu.Unlock()
		return false
	}
	ownedProbeMu.Unlock()
	select {
	case <-p.ingressAck:
	case <-p.ctx.Done():
		return false
	}
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	return validOwned(p) && !p.saturated && p.ingressMatches == 1
}

func boundProbe(p *ownedProbeLease, k probeKey) bool {
	return p != nil && p.bound != nil && *p.bound == k
}
func retiredOwnedSocket(mark probeMark, m *C.Metadata) bool {
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	p := mark.lease
	if validOwned(p) || p == nil {
		return false
	}
	// 尚未分类时只能对本专用精确域名失败关闭，不能将撤销后的例外降为 DIRECT。
	return boundProbe(p, mark.key) || (p.bound == nil && m.RuleHost() == p.host)
}

// 每个 handler 只持自己的原始键，最多 32 个短期观察者，不建立全量连接索引。
// 未绑定的观察者在 bind/撤销时立即分类退出；仅精确命中的本轮 socket 等真实 handler 收口。
func observeOwnedIngress(mark probeMark, inbound net.Conn) func() {
	ownedProbeMu.Lock()
	p := mark.lease
	if !validOwned(p) {
		ownedProbeMu.Unlock()
		return func() {
			if mark.cancel != nil {
				mark.cancel()
			}
		}
	}
	if p.observers >= 32 {
		p.saturated = true
		ownedProbeMu.Unlock()
		return func() {
			if mark.cancel != nil {
				mark.cancel()
			}
		}
	}
	p.observers++
	p.pending++
	ownedProbeMu.Unlock()
	done, exited := make(chan struct{}), make(chan struct{})
	go func() {
		defer close(exited)
		defer func() {
			ownedProbeMu.Lock()
			defer ownedProbeMu.Unlock()
			p.observers--
			p.pending--
			if p.retired && p.pending == 0 {
				close(p.drained)
			}
		}()
		select {
		case <-p.bindReady:
		case <-p.ctx.Done():
		case <-done:
			return
		}
		ownedProbeMu.Lock()
		match := boundProbe(p, mark.key)
		if match {
			// 晚绑定前若已走普通路径，可能涉及共享transport；不谎称release可证明收口。
			if mark.dialUnowned != nil && *mark.dialUnowned {
				p.saturated = true
			}
			p.ingressMatches++
			if p.ingressMatches == 1 {
				close(p.ingressAck)
			} else {
				p.saturated = true
			}
		}
		ownedProbeMu.Unlock()
		if !match {
			return
		}
		select {
		case <-p.ctx.Done():
			mark.cancel()
			_ = inbound.Close()
			<-done
		case <-done:
		}
	}()
	var once sync.Once
	return func() { once.Do(func() { close(done); <-exited; mark.cancel() }) }
}

func isBoundProbeSocket(mark probeMark) bool {
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	return boundProbe(mark.lease, mark.key)
}

// mark 的 ctx 不继承租约截止；未命中用户流量不会因探针 TTL 被关闭。
// 回调在远端刚返回就安装，覆盖随后晚绑定及 NeedHandshake.Write 的窗口。
func closeRemoteOnProbeCancel(mark probeMark, remote net.Conn) func() {
	return closeRemoteOnContextCancel(mark.ctx, remote)
}

func closeRemoteOnContextCancel(ctx context.Context, remote net.Conn) func() {
	if ctx == nil {
		return func() {}
	}
	ended := make(chan struct{})
	stop := context.AfterFunc(ctx, func() { _ = remote.Close(); close(ended) })
	return func() {
		if !stop() {
			<-ended
		}
	}
}

// 无法登记入站或饱和不能假装物理收口，客户端必须永久关闭该source。
func OwnedProbeReleaseSafe(token string) bool {
	ownedProbeMu.Lock()
	defer ownedProbeMu.Unlock()
	p := ownedProbe
	if p == nil {
		p = ownedDraining
	}
	return p != nil && p.token == token && !p.saturated && (p.bound == nil || p.ingressMatches == 1)
}
