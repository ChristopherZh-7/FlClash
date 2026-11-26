package core

import (
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
)

func TestListenerStatsTracksRatesAndClosedTotals(t *testing.T) {
	open := map[string]bool{}
	clock := time.Unix(1000, 0)
	tracker := newListenerStatsTracker()
	tracker.now = func() time.Time { return clock }
	tracker.isOpen = func(id string) bool { return open[id] }

	c1 := newPipeTracker(t)
	c1.Info().Metadata.InName = "L1"
	open[c1.ID()] = true
	tracker.track("L1", c1)

	snap0 := tracker.snapshot()
	if snap0["L1"].Connections != 1 || snap0["L1"].TotalUp != 0 {
		t.Fatalf("snap0 = %+v, want 1 conn, 0 total", snap0["L1"])
	}

	c1.Info().UploadTotal.Add(2000)
	c1.Info().DownloadTotal.Add(4000)
	clock = clock.Add(2 * time.Second)
	snap1 := tracker.snapshot()
	if snap1["L1"].Up != 1000 || snap1["L1"].Down != 2000 {
		t.Fatalf("snap1 speed = %d/%d, want 1000/2000", snap1["L1"].Up, snap1["L1"].Down)
	}
	if snap1["L1"].TotalUp != 2000 || snap1["L1"].TotalDown != 4000 {
		t.Fatalf("snap1 totals = %d/%d, want 2000/4000", snap1["L1"].TotalUp, snap1["L1"].TotalDown)
	}

	open[c1.ID()] = false
	clock = clock.Add(time.Second)
	snap2 := tracker.snapshot()
	if snap2["L1"].Connections != 0 || snap2["L1"].TotalUp != 2000 || snap2["L1"].TotalDown != 4000 {
		t.Fatalf("snap2 after close = %+v", snap2["L1"])
	}

	tracker.resetTotals()
	snap3 := tracker.snapshot()
	if snap3["L1"].TotalUp != 0 || snap3["L1"].TotalDown != 0 {
		t.Fatalf("snap3 after reset = %+v", snap3["L1"])
	}
}

func TestListenerStatsTracksDefaultMixedInbound(t *testing.T) {
	open := map[string]bool{}
	tracker := newListenerStatsTracker()
	tracker.isOpen = func(id string) bool { return open[id] }
	mixedActive := true
	tracker.mixedPortActive = func(port int) bool { return mixedActive && port == 7890 }

	cfg := &config.Config{
		General: &config.General{
			MixedPort: 7890,
			AllowLan:  false,
		},
	}
	tracker.syncListeners(cfg, true)

	c := newPipeTracker(t)
	c.Info().Metadata.InName = defaultMixedInboundName
	c.Info().DownloadTotal.Add(1024)
	open[c.ID()] = true
	tracker.track(normalizeListenerStatName(c.Info().Metadata.InName), c)

	if got := normalizeListenerStatName(""); got != "" {
		t.Fatalf("normalizeListenerStatName(\"\") = %q, want empty", got)
	}

	snap := tracker.snapshot()
	got, ok := snap[defaultListenerStatName]
	if !ok || !got.Running || got.Address != "127.0.0.1:7890" || got.TotalDown != 1024 {
		t.Fatalf("default stat = %+v (ok=%v)", got, ok)
	}

	mixedActive = false
	tracker.syncListeners(cfg, true)
	if tracker.snapshot()[defaultListenerStatName].Running {
		t.Fatalf("expected running=false when mixed-port failed to bind")
	}

	tracker.syncListeners(nil, false)
	snapStopped := tracker.snapshot()
	if snapStopped[defaultListenerStatName].Running {
		t.Fatalf("expected running=false after stop")
	}
}

type fakeInboundConfig struct {
	name string
	port int
}

func (c fakeInboundConfig) Name() string            { return c.name }
func (c fakeInboundConfig) Equal(other C.InboundConfig) bool {
	o, ok := other.(fakeInboundConfig)
	return ok && c == o
}

type fakeInboundListener struct {
	cfg  fakeInboundConfig
	addr string
}

func (l *fakeInboundListener) Name() string            { return l.cfg.name }
func (l *fakeInboundListener) Listen(C.Tunnel) error   { return nil }
func (l *fakeInboundListener) Close() error            { l.addr = ""; return nil }
func (l *fakeInboundListener) Address() string         { return l.addr }
func (l *fakeInboundListener) RawAddress() string      { return l.addr }
func (l *fakeInboundListener) Config() C.InboundConfig { return l.cfg }

func TestListenerStatsPreservesUnchangedListenersAcrossReload(t *testing.T) {
	tracker := newListenerStatsTracker()
	tracker.mixedPortActive = func(int) bool { return false }

	defaultActive := &fakeInboundListener{
		cfg:  fakeInboundConfig{name: "__default__", port: 7890},
		addr: "127.0.0.1:7890",
	}
	tracker.syncListeners(&config.Config{
		Listeners: map[string]C.InboundListener{
			"__default__": defaultActive,
		},
	}, true)

	if got := tracker.snapshot()["__default__"]; !got.Running || got.Address != "127.0.0.1:7890" {
		t.Fatalf("initial __default__ = %+v, want running on 127.0.0.1:7890", got)
	}

	// Simulate PatchInboundListeners reload where __default__ is unchanged (so the
	// newly parsed object is never Listen()'d and has Address() == ""), listener2
	// fails to bind (Address() == ""), and listener3 binds cleanly.
	tracker.syncListeners(&config.Config{
		Listeners: map[string]C.InboundListener{
			"__default__":   &fakeInboundListener{cfg: fakeInboundConfig{name: "__default__", port: 7890}, addr: ""},
			"fl_listener_2": &fakeInboundListener{cfg: fakeInboundConfig{name: "fl_listener_2", port: 7881}, addr: ""},
			"fl_listener_3": &fakeInboundListener{cfg: fakeInboundConfig{name: "fl_listener_3", port: 7882}, addr: "127.0.0.1:7882"},
		},
	}, true)

	snap := tracker.snapshot()
	if !snap["__default__"].Running || snap["__default__"].Address != "127.0.0.1:7890" {
		t.Fatalf("after reload __default__ = %+v, want preserved running state", snap["__default__"])
	}
	if snap["fl_listener_2"].Running {
		t.Fatalf("after reload fl_listener_2 = %+v, want running=false on bind failure", snap["fl_listener_2"])
	}
	if !snap["fl_listener_3"].Running || snap["fl_listener_3"].Address != "127.0.0.1:7882" {
		t.Fatalf("after reload fl_listener_3 = %+v, want running on 127.0.0.1:7882", snap["fl_listener_3"])
	}

	// When __default__ changes port and fails to bind, it must drop to running=false.
	tracker.syncListeners(&config.Config{
		Listeners: map[string]C.InboundListener{
			"__default__": &fakeInboundListener{cfg: fakeInboundConfig{name: "__default__", port: 7891}, addr: ""},
		},
	}, true)
	if snap2 := tracker.snapshot(); snap2["__default__"].Running {
		t.Fatalf("after failed port change __default__ = %+v, want running=false", snap2["__default__"])
	}
}
