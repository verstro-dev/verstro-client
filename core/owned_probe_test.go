package core

import (
	"encoding/json"
	"testing"
)

func TestOwnedProbeRequestStrictAndUnknown(t *testing.T) {
	for _, v := range []string{`{}`, `{"op":"read","token":"x","extra":1}`, `null`, `{"op":"begin","host":"api.verstro.com"}`} {
		if r := handleOwnedProbe(json.RawMessage(v)); r.Verdict != "unknown" {
			t.Fatalf("accepted %s", v)
		}
	}
	var m map[string]any
	b, _ := json.Marshal(handleOwnedProbe(json.RawMessage(`{}`)))
	json.Unmarshal(b, &m)
	if len(m) != 2 || m["schema"] != "verstro.owned-probe/v1" {
		t.Fatal(string(b))
	}
}
func TestOwnedProbeSerialFencesReplay(t *testing.T) {
	old := lastOwnedSerial
	defer func() { lastOwnedSerial = old }()
	lastOwnedSerial = 0
	if !advanceOwnedSerial(1, true) {
		t.Fatal("first")
	}
	advanceOwnedSerial(1, false)
	if advanceOwnedSerial(1, true) {
		t.Fatal("replayed begin")
	}
	advanceOwnedSerial(3, false)
	if advanceOwnedSerial(2, true) || advanceOwnedSerial(3, true) {
		t.Fatal("release before delayed begin")
	}
	if !advanceOwnedSerial(4, true) {
		t.Fatal("new round")
	}
}
