package listener

import (
	"errors"
	C "github.com/metacubex/mihomo/constant"
	LC "github.com/metacubex/mihomo/listener/config"
	"net"
	"sync"
	"testing"
)

type fakeRuntimeTun struct {
	config          LC.Tun
	reloads, closes int
}

func (f *fakeRuntimeTun) Config() LC.Tun        { return f.config }
func (f *fakeRuntimeTun) Address() string       { return "synthetic" }
func (f *fakeRuntimeTun) InterfaceName() string { return "utun-test" }
func (f *fakeRuntimeTun) OnReload()             { f.reloads++ }
func (f *fakeRuntimeTun) Close() error          { f.closes++; return nil }
func setupRuntimeTest(t *testing.T) *fakeRuntimeTun {
	t.Helper()
	oldFactory, oldLookup := newTunListener, lookupTunInterface
	oldConf, oldRevision := LastTunConf, tunRevision
	f := &fakeRuntimeTun{}
	newTunListener = func(c LC.Tun, _ C.Tunnel) (runtimeTunListener, error) { f.config = c; return f, nil }
	lookupTunInterface = func(string) (*net.Interface, error) { return &net.Interface{Flags: net.FlagUp}, nil }
	tunRevision = 0
	t.Cleanup(func() {
		Cleanup()
		newTunListener = oldFactory
		lookupTunInterface = oldLookup
		LastTunConf = oldConf
		tunRevision = oldRevision
	})
	return f
}
func TestTunRuntimeLifecycle(t *testing.T) {
	f := setupRuntimeTest(t)
	if s := GetTunRuntimeState(); s.Created || s.InterfaceUp {
		t.Fatalf("无owner不可确认: %+v", s)
	}
	c := LC.Tun{Enable: true}
	ReCreateTun(c, nil)
	s := GetTunRuntimeState()
	if !s.Created || !s.InterfaceUp || s.Revision != 1 {
		t.Fatalf("创建: %+v", s)
	}
	ReCreateTun(c, nil)
	if s = GetTunRuntimeState(); s.Revision != 2 || !s.Created || f.reloads != 1 {
		t.Fatalf("重载: %+v", s)
	}
	StopListener()
	if s = GetTunRuntimeState(); s.Created || s.InterfaceUp || s.Revision != 3 || f.closes != 1 {
		t.Fatalf("停止: %+v", s)
	}
	ReCreateTun(c, nil)
	Cleanup()
	if s = GetTunRuntimeState(); s.Created || s.InterfaceUp || s.Revision != 5 {
		t.Fatalf("清理: %+v", s)
	}
}
func TestTunRuntimeFailedCreationDoesNotTrustConfig(t *testing.T) {
	setupRuntimeTest(t)
	newTunListener = func(LC.Tun, C.Tunnel) (runtimeTunListener, error) { return nil, errors.New("SECRET_RAW_ERROR") }
	ReCreateTun(LC.Tun{Enable: true}, nil)
	s := GetTunRuntimeState()
	if s.Created || s.InterfaceUp || s.Revision != 1 {
		t.Fatalf("失败不可确认: %+v", s)
	}
}
func TestTunRuntimeInterfaceAbsentOrDown(t *testing.T) {
	setupRuntimeTest(t)
	ReCreateTun(LC.Tun{Enable: true}, nil)
	for _, lookup := range []func(string) (*net.Interface, error){
		func(string) (*net.Interface, error) { return nil, errors.New("missing") },
		func(string) (*net.Interface, error) { return &net.Interface{}, nil },
	} {
		lookupTunInterface = lookup
		if s := GetTunRuntimeState(); !s.Created || s.InterfaceUp {
			t.Fatalf("不可将owner当kernel UP: %+v", s)
		}
	}
}
func TestTunRuntimeDisabledAndConcurrentRead(t *testing.T) {
	setupRuntimeTest(t)
	var wg sync.WaitGroup
	wg.Add(2)
	go func() {
		defer wg.Done()
		for i := 0; i < 100; i++ {
			ReCreateTun(LC.Tun{Enable: true}, nil)
			Cleanup()
		}
	}()
	go func() {
		defer wg.Done()
		for i := 0; i < 100; i++ {
			s := GetTunRuntimeState()
			if s.InterfaceUp && !s.Created {
				t.Error("非一致snapshot")
			}
		}
	}()
	wg.Wait()
	ReCreateTun(LC.Tun{Enable: false}, nil)
	if s := GetTunRuntimeState(); s.Created || s.InterfaceUp {
		t.Fatalf("禁用: %+v", s)
	}
}
