package core

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/listener/inbound"
	"github.com/metacubex/mihomo/rules/common"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

func mustMixedListener(t *testing.T, opt inbound.MixedOption) C.InboundListener {
	t.Helper()
	l, err := inbound.NewMixed(&opt)
	if err != nil {
		t.Fatalf("NewMixed(%+v) failed: %v", opt, err)
	}
	return l
}

func TestChangedListenerInboundsDetectsSubRuleAndProxyChanges(t *testing.T) {
	defSubPrev := mustMixedListener(t, inbound.MixedOption{
		BaseOption: inbound.BaseOption{
			NameStr:      defaultListenerStatName,
			Listen:       "127.0.0.1",
			Port:         "7890",
			SpecialRules: "__fl_listener___default__",
		},
	})
	defSubNext := mustMixedListener(t, inbound.MixedOption{
		BaseOption: inbound.BaseOption{
			NameStr:      defaultListenerStatName,
			Listen:       "127.0.0.1",
			Port:         "7890",
			SpecialRules: "__fl_listener___default__",
		},
	})
	nxUnchangedPrev := mustMixedListener(t, inbound.MixedOption{
		BaseOption: inbound.BaseOption{
			NameStr:      "fl_listener_nx",
			Listen:       "127.0.0.1",
			Port:         "7777",
			SpecialProxy: "TW 07",
		},
	})
	nxUnchangedNext := mustMixedListener(t, inbound.MixedOption{
		BaseOption: inbound.BaseOption{
			NameStr:      "fl_listener_nx",
			Listen:       "127.0.0.1",
			Port:         "7777",
			SpecialProxy: "TW 07",
		},
	})

	prev := &config.Config{
		General: &config.General{MixedPort: 0},
		Listeners: map[string]C.InboundListener{
			defaultListenerStatName: defSubPrev,
			"fl_listener_nx":        nxUnchangedPrev,
		},
		SubRules: map[string][]C.Rule{
			"__fl_listener___default__": {common.NewMatch("SG 01")},
		},
	}
	next := &config.Config{
		General: &config.General{MixedPort: 0},
		Listeners: map[string]C.InboundListener{
			defaultListenerStatName: defSubNext,
			"fl_listener_nx":        nxUnchangedNext,
		},
		SubRules: map[string][]C.Rule{
			"__fl_listener___default__": {common.NewMatch("TW 01")},
		},
	}

	changed := changedListenerInbounds(prev, next)
	if _, ok := changed[defaultListenerStatName]; !ok {
		t.Fatalf("expected %s to be marked changed, got %v", defaultListenerStatName, changed)
	}
	if _, ok := changed["fl_listener_nx"]; ok {
		t.Fatalf("expected unchanged listener fl_listener_nx not to be marked changed, got %v", changed)
	}
}

func TestChangedListenerInboundsDetectsDefaultMixedToCustomSwitch(t *testing.T) {
	prev := &config.Config{
		General:   &config.General{MixedPort: 7890},
		Listeners: map[string]C.InboundListener{},
	}
	next := &config.Config{
		General: &config.General{MixedPort: 0},
		Listeners: map[string]C.InboundListener{
			defaultListenerStatName: mustMixedListener(t, inbound.MixedOption{
				BaseOption: inbound.BaseOption{
					NameStr:      defaultListenerStatName,
					Listen:       "127.0.0.1",
					Port:         "7890",
					SpecialProxy: "TW 01",
				},
			}),
		},
	}

	changed := changedListenerInbounds(prev, next)
	if _, ok := changed[defaultListenerStatName]; !ok {
		t.Fatalf("expected %s to be marked changed when leaving native mixed-port, got %v", defaultListenerStatName, changed)
	}
}

func TestCloseConnectionsMatchingOnlyClosesTargetedInbounds(t *testing.T) {
	cDefaultCustom := newPipeTracker(t)
	cDefaultCustom.Info().Metadata.InName = defaultListenerStatName
	cDefaultMixed := newPipeTracker(t)
	cDefaultMixed.Info().Metadata.InName = defaultMixedInboundName
	cOther := newPipeTracker(t)
	cOther.Info().Metadata.InName = "fl_listener_nx"

	statistic.DefaultManager.Join(cDefaultCustom)
	statistic.DefaultManager.Join(cDefaultMixed)
	statistic.DefaultManager.Join(cOther)
	t.Cleanup(func() {
		_ = cDefaultCustom.Close()
		_ = cDefaultMixed.Close()
		_ = cOther.Close()
	})

	closeConnectionsForInbounds(map[string]struct{}{
		defaultListenerStatName: {},
	})

	if statistic.DefaultManager.Get(cDefaultCustom.ID()) != nil {
		t.Fatalf("expected __default__ connection to be closed")
	}
	if statistic.DefaultManager.Get(cDefaultMixed.ID()) != nil {
		t.Fatalf("expected DEFAULT-MIXED connection to be closed")
	}
	if statistic.DefaultManager.Get(cOther.ID()) == nil {
		t.Fatalf("expected fl_listener_nx connection to remain open")
	}
}

func TestRuleSplitSubRulesWithGeositeParseAndMatch(t *testing.T) {
	assetsDir := filepath.Join("..", "assets", "data")
	geoSiteSrc := filepath.Join(assetsDir, "GEOSITE.dat")
	geoIpSrc := filepath.Join(assetsDir, "GEOIP.metadb")
	if _, err := os.Stat(geoSiteSrc); err != nil {
		t.Skipf("GEOSITE.dat not present at %s: %v", geoSiteSrc, err)
	}

	home := t.TempDir()
	for _, name := range []string{"GEOSITE.dat", "GEOIP.metadb", "GEOIP.dat"} {
		src := filepath.Join(assetsDir, name)
		data, err := os.ReadFile(src)
		if err != nil {
			if name == "GEOIP.dat" {
				continue
			}
			t.Fatalf("read %s: %v", src, err)
		}
		if err := os.WriteFile(filepath.Join(home, name), data, 0o600); err != nil {
			t.Fatalf("write %s: %v", name, err)
		}
	}
	if _, err := os.Stat(geoIpSrc); err == nil {
		// mihomo reads Country.mmdb by default when geodata-mode is false.
		data, _ := os.ReadFile(geoIpSrc)
		_ = os.WriteFile(filepath.Join(home, "Country.mmdb"), data, 0o600)
	}
	prevHome := C.Path.HomeDir()
	C.SetHomeDir(home)
	t.Cleanup(func() { C.SetHomeDir(prevHome) })

	yamlCfg := []byte(`
mixed-port: 0
mode: rule
proxies:
  - name: SG 01
    type: socks5
    server: 127.0.0.1
    port: 1080
sub-rules:
  __fl_listener___default__:
    - GEOSITE,private,DIRECT
    - GEOSITE,cn,DIRECT
    - GEOIP,private,DIRECT,no-resolve
    - GEOIP,CN,DIRECT,no-resolve
    - MATCH,SG 01
listeners:
  - name: __default__
    type: mixed
    port: 7890
    listen: 127.0.0.1
    rule: __fl_listener___default__
rules:
  - MATCH,DIRECT
`)
	parsed, err := config.Parse(yamlCfg)
	if err != nil {
		t.Fatalf("config.Parse failed: %v", err)
	}
	rules := parsed.SubRules["__fl_listener___default__"]
	if len(rules) != 5 {
		t.Fatalf("sub-rule count = %d, want 5", len(rules))
	}

	matchHost := func(host string) string {
		md := &C.Metadata{Host: host}
		for _, r := range rules {
			if matched, adapter := r.Match(md, C.RuleMatchHelper{}); matched {
				return adapter
			}
		}
		return ""
	}
	if got := matchHost("www.baidu.com"); got != "DIRECT" {
		t.Fatalf("www.baidu.com matched %q, want DIRECT", got)
	}
	if got := matchHost("myip.ipip.net"); got != "DIRECT" {
		t.Fatalf("myip.ipip.net matched %q, want DIRECT", got)
	}
	if got := matchHost("www.bybit.com"); got != "SG 01" {
		t.Fatalf("www.bybit.com matched %q, want SG 01", got)
	}
}
