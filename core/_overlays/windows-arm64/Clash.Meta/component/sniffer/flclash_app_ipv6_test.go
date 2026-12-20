//go:build windows && arm64

package sniffer

import (
	"bytes"
	"io"
	"net/netip"
	"testing"

	N "github.com/metacubex/mihomo/common/net"
	C "github.com/metacubex/mihomo/constant"
	S "github.com/metacubex/mihomo/constant/sniffer"
)

func TestFlClashAppIPv6Scope(t *testing.T) {
	loop := netip.MustParseAddr("127.0.0.1")
	base := C.Metadata{NetWork: C.TCP, Type: C.SOCKS5, SrcIP: loop, InIP: loop, InPort: 37800, InName: "fl_proc_example", SpecialProxy: "node", DstIP: netip.MustParseAddr("2001:db8::1"), DstPort: 443}
	cfg := Config{Enable: true, ParsePureIp: false, Sniffers: map[S.Type]SnifferConfig{S.TLS: {OverrideDest: true}, S.HTTP: {OverrideDest: true}}}
	d, err := NewDispatcher(&cfg)
	if err != nil {
		t.Fatal(err)
	}
	for name, alter := range map[string]func(*C.Metadata){
		"IPv4":          func(m *C.Metadata) { m.DstIP = netip.MustParseAddr("192.0.2.1") },
		"mapped":        func(m *C.Metadata) { m.DstIP = netip.MustParseAddr("::ffff:192.0.2.1") },
		"LAN":           func(m *C.Metadata) { m.DstIP = netip.MustParseAddr("fd00::1") },
		"link-local":    func(m *C.Metadata) { m.DstIP = netip.MustParseAddr("fe80::1") },
		"UDP":           func(m *C.Metadata) { m.NetWork = C.UDP },
		"port":          func(m *C.Metadata) { m.DstPort = 80 },
		"otherListener": func(m *C.Metadata) { m.InName = "DEFAULT-MIXED" },
		"mixed":         func(m *C.Metadata) { m.InPort = 7890 },
		"named":         func(m *C.Metadata) { m.Host = "already.example" },
		"nonLocal":      func(m *C.Metadata) { m.SrcIP = netip.MustParseAddr("192.0.2.2") },
		"direct":        func(m *C.Metadata) { m.SpecialProxy = "DIRECT" },
		"block":         func(m *C.Metadata) { m.SpecialProxy = "REJECT" },
		"unpinned":      func(m *C.Metadata) { m.SpecialProxy = "" },
	} {
		t.Run(name, func(t *testing.T) {
			m := base
			alter(&m)
			if d.forAppIPv6TLS(&m) != d {
				t.Fatal("unexpected TLS override")
			}
		})
	}
	for _, test := range []struct {
		name, sni    string
		skip, expect bool
	}{
		{"happy", "service.example", false, true}, {"no_sni", "", false, false}, {"excluded", "excluded.example", true, false},
	} {
		t.Run(test.name, func(t *testing.T) {
			cfg.SkipDomain = []C.DomainMatcher{domainMatcherFunc(func(s string) bool { return test.skip })}
			sd, err := NewDispatcher(&cfg)
			if err != nil {
				t.Fatal(err)
			}
			m := base
			hello := makeTestTLSRecords(makeTestClientHello(test.sni, 96), 19)
			raw := &chunkedConn{t: t, chunks: [][]byte{hello[:4], hello[4:12], hello[12:]}}
			t.Cleanup(raw.stopTimer)
			conn := N.NewBufferedConn(raw)
			if sd.TCPSniff(conn, &m) != test.expect || m.SpecialProxy != base.SpecialProxy || sd.parsePureIp {
				t.Fatal("scope or target changed")
			}
			if test.expect && (m.Host != test.sni || m.DstIP.IsValid()) {
				t.Fatalf("bad TLS routing: %s", m.Host)
			}
			if !test.expect && (m.Host != "" || m.DstIP != base.DstIP) {
				t.Fatal("address fallback failed")
			}
			payload := make([]byte, len(hello))
			if _, err := io.ReadFull(conn, payload); err != nil || !bytes.Equal(hello, payload) {
				t.Fatal("TLS bytes changed")
			}
		})
	}
	cfg.Sniffers[S.TLS] = SnifferConfig{OverrideDest: false}
	sd, _ := NewDispatcher(&cfg)
	if sd.forAppIPv6TLS(&base) != sd {
		t.Fatal("explicit TLS override disabled")
	}
	cfg.Enable = false
	sd, _ = NewDispatcher(&cfg)
	if sd.forAppIPv6TLS(&base) != sd {
		t.Fatal("disabled sniffer")
	}
}
