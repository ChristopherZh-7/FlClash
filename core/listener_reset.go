package core

import (
	"encoding/json"
	"strings"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

func listenerSpecialRules(l C.InboundListener) string {
	if l == nil || l.Config() == nil {
		return ""
	}
	raw, err := json.Marshal(l.Config())
	if err != nil {
		return ""
	}
	var fields struct {
		SpecialRules string `json:"SpecialRules"`
	}
	if err := json.Unmarshal(raw, &fields); err != nil {
		return ""
	}
	return fields.SpecialRules
}

func subRulesSignature(rules []C.Rule) string {
	if len(rules) == 0 {
		return ""
	}
	var b strings.Builder
	for _, r := range rules {
		if r == nil {
			continue
		}
		b.WriteString(r.RuleType().String())
		b.WriteByte('|')
		b.WriteString(r.Payload())
		b.WriteByte('|')
		b.WriteString(r.Adapter())
		b.WriteByte('\n')
	}
	return b.String()
}

func changedListenerInbounds(prev, next *config.Config) map[string]struct{} {
	if prev == nil {
		return nil
	}
	changed := map[string]struct{}{}
	modeChanged := prev.General != nil && next != nil && next.General != nil &&
		prev.General.Mode != next.General.Mode

	for name, prevListener := range prev.Listeners {
		normName := normalizeListenerStatName(name)
		var nextListener C.InboundListener
		if next != nil {
			nextListener = next.Listeners[name]
		}
		if nextListener == nil || prevListener == nil ||
			!prevListener.Config().Equal(nextListener.Config()) {
			changed[normName] = struct{}{}
			continue
		}
		ruleName := listenerSpecialRules(prevListener)
		if ruleName != "" {
			var nextRules []C.Rule
			if next != nil {
				nextRules = next.SubRules[ruleName]
			}
			if modeChanged ||
				subRulesSignature(prev.SubRules[ruleName]) != subRulesSignature(nextRules) {
				changed[normName] = struct{}{}
			}
		}
	}

	prevDefaultNative := prev.General != nil && prev.General.MixedPort > 0 &&
		prev.Listeners[defaultListenerStatName] == nil
	nextDefaultNative := next != nil && next.General != nil && next.General.MixedPort > 0 &&
		next.Listeners[defaultListenerStatName] == nil
	if prevDefaultNative {
		if !nextDefaultNative ||
			prev.General.MixedPort != next.General.MixedPort ||
			modeChanged {
			changed[defaultListenerStatName] = struct{}{}
		}
	}

	if len(changed) == 0 {
		return nil
	}
	return changed
}

func closeConnectionsForInbounds(inbounds map[string]struct{}) {
	closeConnectionsMatching(statistic.DefaultManager, inbounds)
}

func closeConnectionsMatching(manager *statistic.Manager, inbounds map[string]struct{}) {
	if manager == nil || len(inbounds) == 0 {
		return
	}
	manager.Range(func(c statistic.Tracker) bool {
		info := c.Info()
		if info == nil || info.Metadata == nil {
			return true
		}
		name := normalizeListenerStatName(info.Metadata.InName)
		if _, ok := inbounds[name]; ok {
			_ = c.Close()
		}
		return true
	})
}
