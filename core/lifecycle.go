package core

import (
	"runtime"
	"runtime/debug"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/component/updater"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

var (
	isInit     atomic.Bool
	isRunning  atomic.Bool
	sdkVersion atomic.Int32
)

func handleInit(params *InitParams) error {
	configMu.Lock()
	defer configMu.Unlock()
	sdkVersion.Store(int32(params.Version))
	constant.SetHomeDir(params.HomeDir)
	initOwnership(params.HomeDir)
	clearSpilledResponses()
	isInit.Store(true)
	return nil
}

func handleInitialized() bool {
	return isInit.Load()
}

func setRunning(running bool) {
	isRunning.Store(running)
}

func handleStartListener() {
	configMu.Lock()
	defer configMu.Unlock()
	setRunning(true)
	updateListeners(currentConfig)
	resolver.ResetConnection()
	// A probe already out left before the TUN routes and over the DNS
	// connections just dropped, so its answer must not stand for this route.
	bumpRouteEpoch()
}

func handleStopListener() {
	configMu.Lock()
	defer configMu.Unlock()
	setRunning(false)
	listener.PatchInboundListeners(nil, tunnel.Tunnel, true)
	listener.StopListener()
	recordAppliedListeners(nil, false)
	resolver.ResetConnection()
	bumpRouteEpoch()
}

func updateListeners(cfg *config.Config) {
	if cfg == nil || !isRunning.Load() {
		recordAppliedListeners(nil, false)
		return
	}
	general := cfg.General
	listener.SetAllowLan(general.AllowLan)
	inbound.SetSkipAuthPrefixes(general.SkipAuthPrefixes)
	inbound.SetAllowedIPs(general.LanAllowedIPs)
	inbound.SetDisAllowedIPs(general.LanDisAllowedIPs)
	listener.SetBindAddress(general.BindAddress)

	// Close legacy ports being disabled before patching custom listeners so a
	// custom listener reusing the same port (e.g. __default__ switching out of
	// mixed-port mode) does not hit an address-in-use conflict.
	if general.Port == 0 {
		listener.ReCreateHTTP(0, tunnel.Tunnel)
	}
	if general.SocksPort == 0 {
		listener.ReCreateSocks(0, tunnel.Tunnel)
	}
	if general.RedirPort == 0 {
		listener.ReCreateRedir(0, tunnel.Tunnel)
	}
	if general.TProxyPort == 0 {
		listener.ReCreateTProxy(0, tunnel.Tunnel)
	}
	if general.MixedPort == 0 {
		listener.ReCreateMixed(0, tunnel.Tunnel)
	}

	listener.PatchInboundListeners(cfg.Listeners, tunnel.Tunnel, true)

	if general.Port != 0 {
		listener.ReCreateHTTP(general.Port, tunnel.Tunnel)
	}
	if general.SocksPort != 0 {
		listener.ReCreateSocks(general.SocksPort, tunnel.Tunnel)
	}
	if general.RedirPort != 0 {
		listener.ReCreateRedir(general.RedirPort, tunnel.Tunnel)
	}
	if general.TProxyPort != 0 {
		listener.ReCreateTProxy(general.TProxyPort, tunnel.Tunnel)
	}
	if general.MixedPort != 0 {
		listener.ReCreateMixed(general.MixedPort, tunnel.Tunnel)
	}
	recordAppliedListeners(cfg, true)

	listener.ReCreateShadowSocks(general.ShadowSocksConfig, tunnel.Tunnel)
	listener.ReCreateVmess(general.VmessConfig, tunnel.Tunnel)
	listener.ReCreateTuic(general.TuicServer, tunnel.Tunnel)
	if !features.Android {
		listener.ReCreateTun(general.Tun, tunnel.Tunnel)
	}
}

func handleShutdown() {
	handleStopLog()
	stopRouteWatch()

	configMu.Lock()
	setRunning(false)
	listener.PatchInboundListeners(nil, tunnel.Tunnel, true)
	listener.StopListener()
	recordAppliedListeners(nil, false)
	updater.StopGeoUpdater()
	executor.Shutdown()
	currentConfig = nil
	isInit.Store(false)
	configMu.Unlock()

	handleForceGC()
}

func handleForceGC() {
	tunnel.InvalidateAllProxies()
	debug.FreeOSMemory()
}

// mihomo loads providers without waiting for them, so its own GC misses their decode buffers.
var (
	loadReleaseDelay  = 2 * time.Second
	releaseLoadMemory = debug.FreeOSMemory

	loadReleaseMu    sync.Mutex
	loadReleaseTimer *time.Timer
)

func scheduleLoadMemoryRelease() {
	loadReleaseMu.Lock()
	defer loadReleaseMu.Unlock()
	if loadReleaseTimer == nil {
		loadReleaseTimer = time.AfterFunc(loadReleaseDelay, func() { releaseLoadMemory() })
		return
	}
	loadReleaseTimer.Reset(loadReleaseDelay)
}

// HeapIdle still counts spans the runtime has already handed back to the OS,
// so the retained-but-unused figure subtracts HeapReleased.
func handleGetMemoryStats() MemoryStats {
	var stats runtime.MemStats
	runtime.ReadMemStats(&stats)
	return MemoryStats{
		Rss:          statistic.DefaultManager.Memory(),
		HeapInuse:    stats.HeapInuse,
		HeapIdle:     stats.HeapIdle - stats.HeapReleased,
		StackInuse:   stats.StackInuse,
		RuntimeOther: stats.MSpanInuse + stats.MCacheInuse + stats.BuckHashSys + stats.GCSys + stats.OtherSys,
	}
}
