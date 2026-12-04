package core

import (
	"encoding/json"
	"testing"
	"time"

	"github.com/metacubex/mihomo/log"
)

func TestProductionLogActionUsesPrivateMinimumWithoutChangingErrorLevel(t *testing.T) {
	oldManager := logSubscriptions
	oldLevel := log.Level()
	log.SetLevel(log.ERROR)
	received := make(chan log.Event, 2)
	logSubscriptions = testCoreLogSubscriptions(func(e log.Event) { received <- e })
	defer func() {
		handleStopLog()
		logSubscriptions = oldManager
		log.SetLevel(oldLevel)
	}()
	start, err := json.Marshal(privateRequest(600000))
	if err != nil {
		t.Fatal(err)
	}
	reply := handleMethodCall(&MethodCall{Method: logStartScopedMethod, Arguments: start})
	var response MethodResponse
	if err := json.Unmarshal(reply, &response); err != nil || response.Error != nil || response.Result != true {
		t.Fatal("private subscription rejected")
	}
	log.Infoln("[TCP] 192.0.2.1:1234 --> www.cloudflare.com:443 using GLOBAL")
	select {
	case e := <-received:
		if e.LogLevel != log.INFO {
			t.Fatal("missing info")
		}
	case <-time.After(time.Second):
		t.Fatal("production handler filtered private info")
	}
	if log.Level() != log.ERROR {
		t.Fatal("global log level changed")
	}
	stop := json.RawMessage(`{"scope":"verstro.android-rel002.info/v1"}`)
	reply = handleMethodCall(&MethodCall{Method: logStopScopedMethod, Arguments: stop})
	if err := json.Unmarshal(reply, &response); err != nil || response.Error != nil || response.Result != true {
		t.Fatal("private stop rejected")
	}
}

func TestProductionDiagnosticScopeDisabledOutsideOptedInAndroidBuild(t *testing.T) {
	manager := newProductionLogSubscriptions()
	defer manager.stop(nil)
	if manager.start(privateRequest(600000)) {
		t.Fatal("non-opted-in production build accepted private scope")
	}
}
