// Package probegeneration 只记录本进程内来源撤销代，不含身份或网络数据。
package probegeneration

import "sync/atomic"

var epoch atomic.Uint64

func Current() uint64 { return epoch.Load() }
func Invalidate()     { epoch.Add(1) }

var tunEpoch atomic.Uint64

func TunCurrent() uint64 { return tunEpoch.Load() }
func InvalidateTun()     { tunEpoch.Add(1); Invalidate() }
