package sniffer

import (
	"runtime"
	"strings"

	C "github.com/metacubex/mihomo/constant"
)

// ProxiFyre receives the address after Windows DNS resolution. A selected node
// can serve a site by name even if it cannot reach that particular IPv6 edge.
// Use the configured TLS parser for just this connection. Do not enable global
// pure-IP parsing, change the selected proxy, or modify the TLS stream.
func (sd *Dispatcher) forAppIPv6TLS(m *C.Metadata) *Dispatcher {
	if runtime.GOOS != "windows" || runtime.GOARCH != "arm64" ||
		!sd.Enable() || sd.parsePureIp || m.NetWork != C.TCP || m.Type != C.SOCKS5 ||
		m.DstPort != 443 || m.Host != "" || !m.DstIP.Is6() || m.DstIP.Is4In6() ||
		!m.DstIP.IsGlobalUnicast() || m.DstIP.IsPrivate() ||
		!m.SrcIP.IsLoopback() || !m.InIP.IsLoopback() ||
		m.InPort < 37800 || m.InPort > 37999 || !strings.HasPrefix(m.InName, "fl_proc_") ||
		m.SpecialProxy == "" || m.SpecialProxy == "DIRECT" || m.SpecialProxy == "REJECT" {
		return sd
	}
	for i, s := range sd.sniffers {
		if _, ok := s.Sniffer.(*TLSSniffer); !ok || !s.config.OverrideDest || !s.SupportPort(m.DstPort) {
			continue
		}
		local := *sd
		// Keep the original skip lists, port policy, failure cache and deadlines.
		local.sniffers = sd.sniffers[i : i+1 : i+1]
		local.parsePureIp = true
		return &local
	}
	return sd
}
