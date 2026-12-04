package core

import (
	"fmt"
	"os"

	"github.com/metacubex/mihomo/constant/features"
	"github.com/metacubex/mihomo/log"
)

var debugStderr = os.Getenv("FLCLASH_CORE_DEBUG") != ""

func logError(format string, args ...any) {
	log.Errorln(format, args...)
	if debugStderr {
		fmt.Fprintf(os.Stderr, "[ERROR] "+format+"\n", args...)
	}
}

var logSubscriptions = newProductionLogSubscriptions()

func newProductionLogSubscriptions() *coreLogSubscriptions {
	manager := newCoreLogSubscriptions(func(event log.Event) { sendMessage(LogMessage, event) })
	manager.allowPrivate = features.Android && androidRel002DiagnosticBuild == "v1"
	return manager
}

func handleStartLog() { logSubscriptions.start(nil) }

func handleStopLog() {
	logSubscriptions.stop(nil)
}

func handleStartScopedLog(fields map[string]any) bool {
	return logSubscriptions.start(fields)
}

func handleStopScopedLog(fields map[string]any) bool {
	private, valid := logStopRequest(fields)
	if !valid || !private || !logSubscriptions.allowPrivate {
		return false
	}
	logSubscriptions.stopPrivate()
	return true
}
