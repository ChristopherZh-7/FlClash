package core

import (
	"fmt"
	"sync"
	"time"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

const (
	defaultListenerStatName = "__default__"
	defaultMixedInboundName = "DEFAULT-MIXED"
)

func normalizeListenerStatName(inName string) string {
	if inName == defaultMixedInboundName {
		return defaultListenerStatName
	}
	return inName
}

type ListenerStat struct {
	Name        string `json:"name"`
	Running     bool   `json:"running"`
	Address     string `json:"address"`
	Up          int64  `json:"up"`
	Down        int64  `json:"down"`
	TotalUp     int64  `json:"total-up"`
	TotalDown   int64  `json:"total-down"`
	Connections int    `json:"connections"`
}

type listenerEntry struct {
	running   bool
	address   string
	closedUp  int64
	closedDn  int64
	lastUp    int64
	lastDn    int64
	lastAt    time.Time
	upSpeed   int64
	downSpeed int64
}

type trackedListenerConn struct {
	inboundName string
	tracker     statistic.Tracker
	upload      int64
	download    int64
}

type listenerStatsTracker struct {
	mu              sync.Mutex
	entries         map[string]*listenerEntry
	active          map[string]C.InboundListener
	conns           map[string]*trackedListenerConn
	now             func() time.Time
	isOpen          func(id string) bool
	mixedPortActive func(port int) bool
}

func newListenerStatsTracker() *listenerStatsTracker {
	return &listenerStatsTracker{
		entries: map[string]*listenerEntry{},
		active:  map[string]C.InboundListener{},
		conns:   map[string]*trackedListenerConn{},
		now:     time.Now,
		isOpen: func(id string) bool {
			return statistic.DefaultManager.Get(id) != nil
		},
		mixedPortActive: func(port int) bool {
			return port > 0 && listener.GetPorts().MixedPort == port
		},
	}
}

var currentListenerStats = newListenerStatsTracker()

func trackListenerTraffic(tracker statistic.Tracker) {
	if tracker == nil {
		return
	}
	info := tracker.Info()
	if info == nil || info.Metadata == nil {
		return
	}
	inName := normalizeListenerStatName(info.Metadata.InName)
	if inName == "" {
		return
	}
	currentListenerStats.track(inName, tracker)
}

func recordAppliedListeners(cfg *config.Config, running bool) {
	currentListenerStats.syncListeners(cfg, running)
}

func resetListenerTraffic() {
	currentListenerStats.resetTotals()
}

func handleGetListenerStats() map[string]ListenerStat {
	return currentListenerStats.snapshot()
}

func (s *listenerStatsTracker) ensureEntryLocked(name string) *listenerEntry {
	entry, ok := s.entries[name]
	if !ok {
		entry = &listenerEntry{}
		s.entries[name] = entry
	}
	return entry
}

func (s *listenerStatsTracker) track(inboundName string, tracker statistic.Tracker) {
	info := tracker.Info()
	s.mu.Lock()
	defer s.mu.Unlock()
	s.ensureEntryLocked(inboundName)
	s.conns[tracker.ID()] = &trackedListenerConn{
		inboundName: inboundName,
		tracker:     tracker,
		upload:      info.UploadTotal.Load(),
		download:    info.DownloadTotal.Load(),
	}
}

func (s *listenerStatsTracker) syncListeners(cfg *config.Config, running bool) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if !running || cfg == nil {
		s.active = map[string]C.InboundListener{}
		for _, entry := range s.entries {
			entry.running = false
			entry.address = ""
			entry.upSpeed = 0
			entry.downSpeed = 0
		}
		return
	}
	present := make(map[string]struct{}, len(cfg.Listeners)+1)
	nextActive := make(map[string]C.InboundListener, len(cfg.Listeners))
	for name, l := range cfg.Listeners {
		present[name] = struct{}{}
		entry := s.ensureEntryLocked(name)
		effective := l
		// PatchInboundListeners skips unchanged listeners and keeps the
		// existing instance listening without calling Listen() on the new one.
		if prev, ok := s.active[name]; ok && prev != nil && prev.Config().Equal(l.Config()) {
			effective = prev
		}
		addr := effective.Address()
		if addr != "" {
			nextActive[name] = effective
		}
		entry.address = addr
		entry.running = addr != ""
	}
	s.active = nextActive
	if _, alreadyListed := present[defaultListenerStatName]; !alreadyListed &&
		cfg.General != nil && cfg.General.MixedPort > 0 {
		present[defaultListenerStatName] = struct{}{}
		entry := s.ensureEntryLocked(defaultListenerStatName)
		if s.mixedPortActive == nil || s.mixedPortActive(cfg.General.MixedPort) {
			host := "127.0.0.1"
			if cfg.General.AllowLan {
				host = "0.0.0.0"
			}
			entry.address = fmt.Sprintf("%s:%d", host, cfg.General.MixedPort)
			entry.running = true
		} else {
			entry.address = ""
			entry.running = false
		}
	}
	for name, entry := range s.entries {
		if _, ok := present[name]; !ok {
			entry.running = false
			entry.address = ""
			entry.upSpeed = 0
			entry.downSpeed = 0
		}
	}
}

func (s *listenerStatsTracker) resetTotals() {
	s.mu.Lock()
	defer s.mu.Unlock()
	for _, entry := range s.entries {
		entry.closedUp = 0
		entry.closedDn = 0
		entry.lastUp = 0
		entry.lastDn = 0
		entry.lastAt = time.Time{}
		entry.upSpeed = 0
		entry.downSpeed = 0
	}
	for _, conn := range s.conns {
		info := conn.tracker.Info()
		conn.upload = info.UploadTotal.Load()
		conn.download = info.DownloadTotal.Load()
		entry := s.ensureEntryLocked(conn.inboundName)
		entry.closedUp -= conn.upload
		entry.closedDn -= conn.download
	}
}

func (s *listenerStatsTracker) snapshot() map[string]ListenerStat {
	s.mu.Lock()
	defer s.mu.Unlock()
	now := s.now()
	activeUp := make(map[string]int64, len(s.entries))
	activeDn := make(map[string]int64, len(s.entries))
	activeCount := make(map[string]int, len(s.entries))

	for id, conn := range s.conns {
		info := conn.tracker.Info()
		up := info.UploadTotal.Load()
		dn := info.DownloadTotal.Load()
		conn.upload = up
		conn.download = dn
		if !s.isOpen(id) {
			entry := s.ensureEntryLocked(conn.inboundName)
			entry.closedUp += up
			entry.closedDn += dn
			delete(s.conns, id)
			continue
		}
		activeUp[conn.inboundName] += up
		activeDn[conn.inboundName] += dn
		activeCount[conn.inboundName]++
	}

	out := make(map[string]ListenerStat, len(s.entries))
	for name, entry := range s.entries {
		totalUp := max(entry.closedUp+activeUp[name], 0)
		totalDn := max(entry.closedDn+activeDn[name], 0)
		if !entry.lastAt.IsZero() {
			elapsed := now.Sub(entry.lastAt).Seconds()
			if elapsed > 0 {
				deltaUp := max(totalUp-entry.lastUp, 0)
				deltaDn := max(totalDn-entry.lastDn, 0)
				entry.upSpeed = int64(float64(deltaUp) / elapsed)
				entry.downSpeed = int64(float64(deltaDn) / elapsed)
			}
		}
		entry.lastUp = totalUp
		entry.lastDn = totalDn
		entry.lastAt = now
		out[name] = ListenerStat{
			Name:        name,
			Running:     entry.running,
			Address:     entry.address,
			Up:          entry.upSpeed,
			Down:        entry.downSpeed,
			TotalUp:     totalUp,
			TotalDown:   totalDn,
			Connections: activeCount[name],
		}
	}
	return out
}
