package core

import (
	"bufio"
	"bytes"
	"crypto/md5"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"net"
	"net/url"
	"os"
	"path/filepath"
	"strings"

	"github.com/metacubex/mihomo/component/age"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/log"
	"go.yaml.in/yaml/v3"
)

// What makes a profile large stays in the Core; the overlay the host sends
// back replaces every other section.
var profileBaseSections = []string{"proxies", "proxy-groups", "sub-rules"}

func handleGetProfileBase(params PathParams) (*ProfileBase, error) {
	defer scheduleLoadMemoryRelease()
	buf, err := os.ReadFile(params.Path)
	if err != nil {
		return nil, err
	}
	digest := sha256.Sum256(buf)
	raw, err := unmarshalRawConfig(buf)
	if err != nil {
		return nil, err
	}
	base := &ProfileBase{
		Digest:      hex.EncodeToString(digest[:]),
		MatchRules:  []string{},
		Proxies:     len(raw.Proxy),
		ProxyGroups: len(raw.ProxyGroup),
		Rules:       len(raw.Rule),
	}
	for _, rule := range raw.Rule {
		if isMatchRule(rule) {
			base.MatchRules = append(base.MatchRules, rule)
		}
	}
	raw.Proxy, raw.ProxyGroup, raw.Rule, raw.SubRules = nil, nil, nil, nil
	base.Config = raw
	return base, nil
}

func handleGetProfileOutbounds(params PathParams) (*ProfileOutbounds, error) {
	defer scheduleLoadMemoryRelease()
	buf, err := os.ReadFile(params.Path)
	if err != nil {
		return nil, err
	}
	raw, err := unmarshalRawConfig(buf)
	if err != nil {
		return nil, err
	}
	return &ProfileOutbounds{Proxies: outboundsOf(raw.Proxy), ProxyGroups: outboundsOf(raw.ProxyGroup)}, nil
}

func outboundsOf(mappings []map[string]any) []ProfileOutbound {
	outbounds := make([]ProfileOutbound, 0, len(mappings))
	for _, mapping := range mappings {
		name, _ := mapping["name"].(string)
		kind, _ := mapping["type"].(string)
		outbounds = append(outbounds, ProfileOutbound{Name: name, Type: kind})
	}
	return outbounds
}

// The merged config goes to the spill directory, so the host reads it as text
// and never decodes it.
func handleBuildProfile(base *SetupBase) (string, error) {
	defer scheduleLoadMemoryRelease()
	document, err := mergeProfileBase(base)
	if err != nil {
		return "", err
	}
	dir, err := makeSpilledResponseDir()
	if err != nil {
		return "", err
	}
	path, err := writeDocumentFile(dir, "*.yaml", document)
	if err != nil {
		return "", err
	}
	scheduleReclaimOwnership()
	return path, nil
}

// Mirrors Rule.parse in Dart, which reads the type from the first field.
func isMatchRule(rule string) bool {
	kind, _, _ := strings.Cut(rule, ",")
	return strings.EqualFold(strings.TrimSpace(kind), "MATCH")
}

func loadConfigWithBase(base *SetupBase, configPath string, extras ...[]ExtraProfileSource) (*config.Config, error) {
	document, err := mergeProfileBase(base)
	if err != nil {
		return nil, err
	}
	if len(extras) > 0 && len(extras[0]) > 0 {
		mergeExtraProfiles(document, extras[0])
	}
	raw := config.DefaultRawConfig()
	if err := document.Decode(raw); err != nil {
		return nil, err
	}
	if err := writeConfigDocument(configPath, document); err != nil {
		return nil, err
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		return nil, err
	}
	return withPlatformLimits(cfg), nil
}

func loadConfigWithExtras(configPath string, extras []ExtraProfileSource) (*config.Config, error) {
	buf, err := os.ReadFile(configPath)
	if err != nil {
		return nil, err
	}
	var document yaml.Node
	if err := yaml.Unmarshal(buf, &document); err != nil {
		return nil, err
	}
	root, err := documentMapping(&document)
	if err != nil {
		return nil, err
	}
	doc := &yaml.Node{Kind: yaml.DocumentNode, Content: []*yaml.Node{root}}
	mergeExtraProfiles(doc, extras)
	raw := config.DefaultRawConfig()
	if err := doc.Decode(raw); err != nil {
		return nil, err
	}
	if err := writeConfigDocument(configPath, doc); err != nil {
		return nil, err
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		return nil, err
	}
	return withPlatformLimits(cfg), nil
}

var builtinOutboundTargets = map[string]struct{}{
	"DIRECT":      {},
	"REJECT":      {},
	"REJECT-DROP": {},
	"PASS":        {},
	"COMPATIBLE":  {},
}

func mergeExtraProfiles(document *yaml.Node, extras []ExtraProfileSource) {
	if document == nil || len(document.Content) == 0 || len(extras) == 0 {
		return
	}
	root := document.Content[0]
	if root == nil || root.Kind != yaml.MappingNode {
		return
	}

	usedOutbounds := map[string]struct{}{}
	collectSequenceNames(mappingValue(root, "proxies"), usedOutbounds)
	collectSequenceNames(mappingValue(root, "proxy-groups"), usedOutbounds)
	usedProviders := map[string]struct{}{}
	collectMappingKeys(mappingValue(root, "proxy-providers"), usedProviders)

	proxiesSeq := ensureSequence(root, "proxies")
	groupsSeq := ensureSequence(root, "proxy-groups")
	var providersMap *yaml.Node
	if existing := resolveAlias(mappingValue(root, "proxy-providers")); existing != nil && existing.Kind == yaml.MappingNode {
		providersMap = existing
	}

	for _, extra := range extras {
		if extra.Prefix == "" {
			continue
		}
		var buf []byte
		var err error
		if extra.Overlay != "" {
			buf = []byte(extra.Overlay)
		} else if extra.Path != "" {
			buf, err = os.ReadFile(extra.Path)
			if err == nil {
				buf, err = age.DecryptBytes(buf)
			}
		}
		if err != nil || len(bytes.TrimSpace(buf)) == 0 {
			if err != nil {
				log.Warnln("skip extra profile %d (%s): %v", extra.ID, extra.Prefix, err)
			}
			continue
		}
		var extraDoc yaml.Node
		if err := yaml.Unmarshal(buf, &extraDoc); err != nil {
			log.Warnln("skip extra profile %d (%s): yaml error: %v", extra.ID, extra.Prefix, err)
			continue
		}
		extraRoot, err := documentMapping(&extraDoc)
		if err != nil {
			log.Warnln("skip extra profile %d (%s): %v", extra.ID, extra.Prefix, err)
			continue
		}
		wrappedExtra := &yaml.Node{Kind: yaml.DocumentNode, Content: []*yaml.Node{extraRoot}}
		inlineAliases(wrappedExtra)
		if bytes.Contains(buf, []byte("short-id")) {
			retagShortIDs(extraRoot)
		}

		renameMap := map[string]string{}
		providerRename := map[string]string{}
		extraServers := []string{}
		seenServers := map[string]struct{}{}
		addExtraServer := func(host string) {
			host = strings.TrimSpace(strings.Trim(host, "[]"))
			if host == "" || net.ParseIP(host) != nil {
				return
			}
			key := strings.ToLower(host)
			if _, ok := seenServers[key]; ok {
				return
			}
			seenServers[key] = struct{}{}
			extraServers = append(extraServers, host)
		}

		extraProxies := resolveAlias(mappingValue(extraRoot, "proxies"))
		extraGroups := resolveAlias(mappingValue(extraRoot, "proxy-groups"))
		extraProviders := resolveAlias(mappingValue(extraRoot, "proxy-providers"))

		// 1. Reserve unique prefixed names for all proxies, groups, and providers in this extra profile.
		if extraProxies != nil && extraProxies.Kind == yaml.SequenceNode {
			for _, item := range extraProxies.Content {
				item = resolveAlias(item)
				if item == nil || item.Kind != yaml.MappingNode {
					continue
				}
				orig := mappingStringValue(item, "name")
				if orig == "" {
					continue
				}
				if _, dup := renameMap[orig]; dup {
					continue
				}
				candidate := extra.Prefix + orig
				if _, exists := usedOutbounds[candidate]; exists {
					continue
				}
				renameMap[orig] = candidate
				usedOutbounds[candidate] = struct{}{}
			}
		}
		if extraGroups != nil && extraGroups.Kind == yaml.SequenceNode {
			for _, item := range extraGroups.Content {
				item = resolveAlias(item)
				if item == nil || item.Kind != yaml.MappingNode {
					continue
				}
				orig := mappingStringValue(item, "name")
				if orig == "" {
					continue
				}
				if _, dup := renameMap[orig]; dup {
					continue
				}
				candidate := extra.Prefix + orig
				if _, exists := usedOutbounds[candidate]; exists {
					continue
				}
				renameMap[orig] = candidate
				usedOutbounds[candidate] = struct{}{}
			}
		}
		if extraProviders != nil && extraProviders.Kind == yaml.MappingNode {
			for i := 0; i+1 < len(extraProviders.Content); i += 2 {
				k := extraProviders.Content[i]
				if k.Kind != yaml.ScalarNode || k.Value == "" {
					continue
				}
				candidate := extra.Prefix + k.Value
				if _, exists := usedProviders[candidate]; exists {
					continue
				}
				providerRename[k.Value] = candidate
				usedProviders[candidate] = struct{}{}
			}
		}

		// 2. Append rewritten proxies.
		if extraProxies != nil && extraProxies.Kind == yaml.SequenceNode {
			seenLocal := map[string]struct{}{}
			for _, item := range extraProxies.Content {
				item = resolveAlias(item)
				if item == nil || item.Kind != yaml.MappingNode {
					continue
				}
				orig := mappingStringValue(item, "name")
				newName, ok := renameMap[orig]
				if !ok {
					continue
				}
				if _, dup := seenLocal[newName]; dup {
					continue
				}
				seenLocal[newName] = struct{}{}
				setMappingScalar(item, "name", newName)
				addExtraServer(mappingStringValue(item, "server"))
				if dp := mappingStringValue(item, "dialer-proxy"); dp != "" {
					if mapped, ok := renameMap[dp]; ok {
						setMappingScalar(item, "dialer-proxy", mapped)
					}
				}
				proxiesSeq.Content = append(proxiesSeq.Content, item)
			}
		}

		// 3. Merge rewritten proxy-providers (confined path + additional-prefix).
		if extraProviders != nil && extraProviders.Kind == yaml.MappingNode && len(providerRename) > 0 {
			if providersMap == nil {
				providersMap = &yaml.Node{Kind: yaml.MappingNode, Tag: "!!map"}
				setMappingValue(root, "proxy-providers", providersMap)
			}
			for i := 0; i+1 < len(extraProviders.Content); i += 2 {
				origKey := extraProviders.Content[i].Value
				newKey, ok := providerRename[origKey]
				if !ok {
					continue
				}
				val := resolveAlias(extraProviders.Content[i+1])
				if val == nil || val.Kind != yaml.MappingNode {
					continue
				}
				if mappingStringValue(val, "type") != "inline" && extra.ProvidersDir != "" {
					urlStr := mappingStringValue(val, "url")
					if parsedURL, parseErr := url.Parse(urlStr); parseErr == nil {
						addExtraServer(parsedURL.Hostname())
					}
					keySeed := "proxy-providers/" + origKey
					if urlStr != "" {
						keySeed = origKey + "@" + urlStr
					}
					sum := md5.Sum([]byte(keySeed))
					setMappingScalar(val, "path", filepath.Join(extra.ProvidersDir, hex.EncodeToString(sum[:])))
				}
				overrideNode := resolveAlias(mappingValue(val, "override"))
				if overrideNode == nil || overrideNode.Kind != yaml.MappingNode {
					overrideNode = &yaml.Node{Kind: yaml.MappingNode, Tag: "!!map"}
					setMappingValue(val, "override", overrideNode)
				}
				existingPrefix := mappingStringValue(overrideNode, "additional-prefix")
				setMappingScalar(overrideNode, "additional-prefix", extra.Prefix+existingPrefix)
				setMappingValue(providersMap, newKey, val)
			}
		}

		// 4. Append rewritten proxy-groups.
		if extraGroups != nil && extraGroups.Kind == yaml.SequenceNode {
			seenLocal := map[string]struct{}{}
			for _, item := range extraGroups.Content {
				item = resolveAlias(item)
				if item == nil || item.Kind != yaml.MappingNode {
					continue
				}
				orig := mappingStringValue(item, "name")
				newName, ok := renameMap[orig]
				if !ok {
					continue
				}
				if _, dup := seenLocal[newName]; dup {
					continue
				}
				seenLocal[newName] = struct{}{}
				setMappingScalar(item, "name", newName)

				if members := resolveAlias(mappingValue(item, "proxies")); members != nil && members.Kind == yaml.SequenceNode {
					rewritten := make([]*yaml.Node, 0, len(members.Content))
					for _, m := range members.Content {
						m = resolveAlias(m)
						if m == nil || m.Kind != yaml.ScalarNode {
							continue
						}
						name := m.Value
						if _, isBuiltin := builtinOutboundTargets[name]; isBuiltin {
							rewritten = append(rewritten, scalarStringNode(name))
							continue
						}
						if mapped, ok := renameMap[name]; ok {
							rewritten = append(rewritten, scalarStringNode(mapped))
						}
					}
					members.Content = rewritten
				}

				if useSeq := resolveAlias(mappingValue(item, "use")); useSeq != nil && useSeq.Kind == yaml.SequenceNode {
					rewritten := make([]*yaml.Node, 0, len(useSeq.Content))
					for _, u := range useSeq.Content {
						u = resolveAlias(u)
						if u == nil || u.Kind != yaml.ScalarNode {
							continue
						}
						if mapped, ok := providerRename[u.Value]; ok {
							rewritten = append(rewritten, scalarStringNode(mapped))
						}
					}
					useSeq.Content = rewritten
				}

				// Skip empty groups (no proxies, providers, or include-all) so mihomo never rejects the config.
				members := resolveAlias(mappingValue(item, "proxies"))
				useSeq := resolveAlias(mappingValue(item, "use"))
				hasMembers := members != nil && members.Kind == yaml.SequenceNode && len(members.Content) > 0
				hasUse := useSeq != nil && useSeq.Kind == yaml.SequenceNode && len(useSeq.Content) > 0
				hasIncludeAll := mappingStringValue(item, "include-all") == "true" ||
					mappingStringValue(item, "include-all-proxies") == "true" ||
					mappingStringValue(item, "include-all-providers") == "true"
				if !hasMembers && !hasUse && !hasIncludeAll {
					continue
				}
				groupsSeq.Content = append(groupsSeq.Content, item)
			}
		}

		// 5. Merge hosts and protect extra proxy server domains from primary fake-ip / loopback DNS hijacking.
		mergeExtraHosts(root, resolveAlias(mappingValue(extraRoot, "hosts")))
		mergeExtraDNS(root, extraRoot, extraServers)
	}
}

func mergeExtraHosts(root, extraHosts *yaml.Node) {
	if extraHosts == nil || extraHosts.Kind != yaml.MappingNode || len(extraHosts.Content) == 0 {
		return
	}
	rootHosts := resolveAlias(mappingValue(root, "hosts"))
	if rootHosts == nil || isNull(rootHosts) || rootHosts.Kind != yaml.MappingNode {
		rootHosts = &yaml.Node{Kind: yaml.MappingNode, Tag: "!!map"}
		setMappingValue(root, "hosts", rootHosts)
	}
	existing := map[string]struct{}{}
	collectMappingKeys(rootHosts, existing)
	for i := 0; i+1 < len(extraHosts.Content); i += 2 {
		k := resolveAlias(extraHosts.Content[i])
		v := resolveAlias(extraHosts.Content[i+1])
		if k == nil || k.Kind != yaml.ScalarNode || k.Value == "" || v == nil {
			continue
		}
		if _, dup := existing[k.Value]; dup {
			continue
		}
		existing[k.Value] = struct{}{}
		setMappingValue(rootHosts, k.Value, v)
	}
}

func isLoopbackNameserver(entry string) bool {
	s := strings.ToLower(strings.TrimSpace(entry))
	if s == "" {
		return false
	}
	if strings.Contains(s, "://") {
		if parsed, err := url.Parse(s); err == nil {
			host := strings.Trim(parsed.Hostname(), "[]")
			if host == "localhost" {
				return true
			}
			if ip := net.ParseIP(host); ip != nil && ip.IsLoopback() {
				return true
			}
		}
		return false
	}
	host := s
	if h, _, err := net.SplitHostPort(s); err == nil {
		host = h
	}
	host = strings.Trim(host, "[]")
	if host == "localhost" {
		return true
	}
	if ip := net.ParseIP(host); ip != nil && ip.IsLoopback() {
		return true
	}
	return false
}

func scalarListFromMapping(mapping *yaml.Node, key string) []string {
	if mapping == nil || mapping.Kind != yaml.MappingNode {
		return nil
	}
	seq := resolveAlias(mappingValue(mapping, key))
	if seq == nil || seq.Kind != yaml.SequenceNode {
		return nil
	}
	out := make([]string, 0, len(seq.Content))
	for _, item := range seq.Content {
		item = resolveAlias(item)
		if item != nil && item.Kind == yaml.ScalarNode && strings.TrimSpace(item.Value) != "" {
			out = append(out, strings.TrimSpace(item.Value))
		}
	}
	return out
}

func nonLoopbackNameservers(list []string) []string {
	out := make([]string, 0, len(list))
	seen := map[string]struct{}{}
	for _, item := range list {
		if isLoopbackNameserver(item) {
			continue
		}
		if _, dup := seen[item]; dup {
			continue
		}
		seen[item] = struct{}{}
		out = append(out, item)
	}
	return out
}

func mergeExtraDNS(root, extraRoot *yaml.Node, servers []string) {
	if len(servers) == 0 {
		return
	}
	dnsNode := resolveAlias(mappingValue(root, "dns"))
	if dnsNode == nil || isNull(dnsNode) || dnsNode.Kind != yaml.MappingNode {
		return
	}

	// 1. Add extra proxy server domains to fake-ip-filter (unless whitelist mode).
	filterMode := strings.ToLower(strings.TrimSpace(mappingStringValue(dnsNode, "fake-ip-filter-mode")))
	if filterMode != "whitelist" {
		filterSeq := resolveAlias(mappingValue(dnsNode, "fake-ip-filter"))
		if filterSeq == nil || isNull(filterSeq) || filterSeq.Kind != yaml.SequenceNode {
			filterSeq = &yaml.Node{Kind: yaml.SequenceNode, Tag: "!!seq"}
			setMappingValue(dnsNode, "fake-ip-filter", filterSeq)
		}
		existing := map[string]struct{}{}
		for _, item := range filterSeq.Content {
			item = resolveAlias(item)
			if item != nil && item.Kind == yaml.ScalarNode {
				existing[strings.ToLower(strings.TrimSpace(item.Value))] = struct{}{}
			}
		}
		for _, server := range servers {
			key := strings.ToLower(server)
			if _, dup := existing[key]; dup {
				continue
			}
			existing[key] = struct{}{}
			filterSeq.Content = append(filterSeq.Content, scalarStringNode(server))
		}
	}

	// 2. When primary sets proxy-server-nameserver (e.g. loopback fake-ip DNS or
	//    a provider-private DoH), route extra server domains through clean
	//    non-loopback resolvers via proxy-server-nameserver-policy.
	primaryProxyNS := scalarListFromMapping(dnsNode, "proxy-server-nameserver")
	if len(primaryProxyNS) == 0 {
		return
	}
	extraDNS := resolveAlias(mappingValue(extraRoot, "dns"))
	var resolvers []string
	for _, candidate := range [][]string{
		scalarListFromMapping(extraDNS, "proxy-server-nameserver"),
		scalarListFromMapping(extraDNS, "default-nameserver"),
		scalarListFromMapping(dnsNode, "direct-nameserver"),
		scalarListFromMapping(dnsNode, "default-nameserver"),
	} {
		if cleaned := nonLoopbackNameservers(candidate); len(cleaned) > 0 {
			resolvers = cleaned
			break
		}
	}
	if len(resolvers) == 0 {
		return
	}

	policyNode := resolveAlias(mappingValue(dnsNode, "proxy-server-nameserver-policy"))
	if policyNode == nil || isNull(policyNode) || policyNode.Kind != yaml.MappingNode {
		policyNode = &yaml.Node{Kind: yaml.MappingNode, Tag: "!!map"}
		setMappingValue(dnsNode, "proxy-server-nameserver-policy", policyNode)
	}
	existingPolicy := map[string]struct{}{}
	for i := 0; i+1 < len(policyNode.Content); i += 2 {
		if k := resolveAlias(policyNode.Content[i]); k != nil && k.Kind == yaml.ScalarNode {
			existingPolicy[strings.ToLower(strings.TrimSpace(k.Value))] = struct{}{}
		}
	}
	for _, server := range servers {
		key := strings.ToLower(server)
		if _, dup := existingPolicy[key]; dup {
			continue
		}
		existingPolicy[key] = struct{}{}
		valSeq := &yaml.Node{Kind: yaml.SequenceNode, Tag: "!!seq"}
		for _, r := range resolvers {
			valSeq.Content = append(valSeq.Content, scalarStringNode(r))
		}
		setMappingValue(policyNode, server, valSeq)
	}
}

func collectSequenceNames(seq *yaml.Node, out map[string]struct{}) {
	seq = resolveAlias(seq)
	if seq == nil || seq.Kind != yaml.SequenceNode {
		return
	}
	for _, item := range seq.Content {
		item = resolveAlias(item)
		if item == nil || item.Kind != yaml.MappingNode {
			continue
		}
		if name := mappingStringValue(item, "name"); name != "" {
			out[name] = struct{}{}
		}
	}
}

func collectMappingKeys(m *yaml.Node, out map[string]struct{}) {
	m = resolveAlias(m)
	if m == nil || m.Kind != yaml.MappingNode {
		return
	}
	for i := 0; i+1 < len(m.Content); i += 2 {
		if k := m.Content[i]; k.Kind == yaml.ScalarNode && k.Value != "" {
			out[k.Value] = struct{}{}
		}
	}
}

func ensureSequence(mapping *yaml.Node, key string) *yaml.Node {
	existing := resolveAlias(mappingValue(mapping, key))
	if existing != nil && existing.Kind == yaml.SequenceNode {
		return existing
	}
	seq := &yaml.Node{Kind: yaml.SequenceNode, Tag: "!!seq"}
	setMappingValue(mapping, key, seq)
	return seq
}

func mappingStringValue(mapping *yaml.Node, key string) string {
	val := resolveAlias(mappingValue(mapping, key))
	if val == nil || val.Kind != yaml.ScalarNode {
		return ""
	}
	return val.Value
}

func scalarStringNode(value string) *yaml.Node {
	return &yaml.Node{Kind: yaml.ScalarNode, Tag: "!!str", Value: value}
}

func setMappingScalar(mapping *yaml.Node, key, value string) {
	setMappingValue(mapping, key, scalarStringNode(value))
}

func mergeProfileBase(base *SetupBase) (*yaml.Node, error) {
	buf, err := os.ReadFile(base.Path)
	if err != nil {
		return nil, err
	}
	if buf, err = age.DecryptBytes(buf); err != nil {
		return nil, fmt.Errorf("decrypt config error: %w", err)
	}
	retag := bytes.Contains(buf, []byte("short-id"))
	var profileDocument, overlayDocument yaml.Node
	if err := yaml.Unmarshal(buf, &profileDocument); err != nil {
		return nil, err
	}
	if err := yaml.Unmarshal([]byte(base.Overlay), &overlayDocument); err != nil {
		return nil, err
	}
	profile, err := documentMapping(&profileDocument)
	if err != nil {
		return nil, err
	}
	root, err := documentMapping(&overlayDocument)
	if err != nil {
		return nil, err
	}
	for _, key := range profileBaseSections {
		if value := mappingValue(profile, key); value != nil {
			if key == "sub-rules" {
				if merged := mergeMappings(value, mappingValue(root, key)); merged != nil {
					setMappingValue(root, key, merged)
					continue
				}
			}
			setMappingValue(root, key, value)
		}
	}
	rules, err := appendRules(mappingValue(root, "rules"), mappingValue(profile, "rules"))
	if err != nil {
		return nil, err
	}
	if rules != nil {
		setMappingValue(root, "rules", rules)
	}
	if retag {
		retagShortIDs(root)
	}
	return &yaml.Node{Kind: yaml.DocumentNode, Content: []*yaml.Node{root}}, nil
}

func documentMapping(document *yaml.Node) (*yaml.Node, error) {
	node := document
	if node.Kind == yaml.DocumentNode && len(node.Content) > 0 {
		node = resolveAlias(node.Content[0])
	}
	switch {
	case node.Kind == yaml.MappingNode:
		return node, nil
	case node.Kind == 0, node.Kind == yaml.DocumentNode, isNull(node):
		return &yaml.Node{Kind: yaml.MappingNode, Tag: "!!map"}, nil
	}
	return nil, fmt.Errorf("line %d: a config must be a mapping", node.Line)
}

// A key the mapping lacks is looked up in its merge keys, as the decoder does.
func mappingValue(mapping *yaml.Node, key string) *yaml.Node {
	var sources []*yaml.Node
	for i := 0; i+1 < len(mapping.Content); i += 2 {
		name, value := mapping.Content[i], mapping.Content[i+1]
		if name.Kind != yaml.ScalarNode {
			continue
		}
		if name.ShortTag() == "!!merge" {
			sources = append(sources, value)
		} else if name.Value == key {
			return value
		}
	}
	for _, source := range sources {
		source = resolveAlias(source)
		candidates := []*yaml.Node{source}
		if source.Kind == yaml.SequenceNode {
			candidates = source.Content
		}
		for _, candidate := range candidates {
			if candidate = resolveAlias(candidate); candidate.Kind == yaml.MappingNode {
				if value := mappingValue(candidate, key); value != nil {
					return value
				}
			}
		}
	}
	return nil
}

func setMappingValue(mapping *yaml.Node, key string, value *yaml.Node) {
	for i := 0; i+1 < len(mapping.Content); i += 2 {
		if name := mapping.Content[i]; name.Kind == yaml.ScalarNode && name.Value == key {
			mapping.Content[i+1] = value
			return
		}
	}
	mapping.Content = append(
		mapping.Content,
		&yaml.Node{Kind: yaml.ScalarNode, Tag: "!!str", Value: key},
		value,
	)
}

func mergeMappings(base, overlay *yaml.Node) *yaml.Node {
	base, overlay = resolveAlias(base), resolveAlias(overlay)
	if overlay == nil || isNull(overlay) || overlay.Kind != yaml.MappingNode || len(overlay.Content) == 0 {
		return nil
	}
	if base == nil || isNull(base) || base.Kind != yaml.MappingNode {
		return overlay
	}
	merged := &yaml.Node{
		Kind:    yaml.MappingNode,
		Tag:     "!!map",
		Content: append([]*yaml.Node(nil), base.Content...),
	}
	for i := 0; i+1 < len(overlay.Content); i += 2 {
		keyNode := overlay.Content[i]
		valNode := overlay.Content[i+1]
		if keyNode.Kind == yaml.ScalarNode {
			setMappingValue(merged, keyNode.Value, valNode)
		} else {
			merged.Content = append(merged.Content, keyNode, valNode)
		}
	}
	return merged
}

// The overlay's rules are the ones the host adds in front of the profile's.
func appendRules(added, profile *yaml.Node) (*yaml.Node, error) {
	if profile == nil {
		return nil, nil
	}
	added, profile = resolveAlias(added), resolveAlias(profile)
	if added == nil || isNull(added) || (added.Kind == yaml.SequenceNode && len(added.Content) == 0) {
		return profile, nil
	}
	if isNull(profile) {
		return added, nil
	}
	if added.Kind != yaml.SequenceNode || profile.Kind != yaml.SequenceNode {
		return nil, fmt.Errorf("line %d: rules must be a list", profile.Line)
	}
	content := make([]*yaml.Node, 0, len(added.Content)+len(profile.Content))
	content = append(append(content, added.Content...), profile.Content...)
	return &yaml.Node{Kind: yaml.SequenceNode, Tag: "!!seq", Content: content}, nil
}

func resolveAlias(node *yaml.Node) *yaml.Node {
	for node != nil && node.Kind == yaml.AliasNode && node.Alias != nil {
		node = node.Alias
	}
	return node
}

func isNull(node *yaml.Node) bool {
	return node.Kind == yaml.ScalarNode && node.ShortTag() == "!!null"
}

// config.yaml is read again without this process: by the Android service
// starting on its own and by mihomo's own reload through the controller.
func writeConfigDocument(path string, document *yaml.Node) error {
	temporary, err := writeDocumentFile(filepath.Dir(path), ".config-*.yaml", document)
	if err != nil {
		return err
	}
	if err := os.Rename(temporary, path); err != nil {
		_ = os.Remove(temporary)
		return err
	}
	scheduleReclaimOwnership()
	return nil
}

func writeDocumentFile(dir, pattern string, document *yaml.Node) (string, error) {
	inlineAliases(document)
	file, err := os.CreateTemp(dir, pattern)
	if err != nil {
		return "", err
	}
	writer := bufio.NewWriterSize(file, 1<<20)
	err = errors.Join(
		encodeConfigMapping(writer, document.Content[0]),
		writer.Flush(),
		file.Close(),
		os.Chmod(file.Name(), 0o644),
	)
	if err != nil {
		_ = os.Remove(file.Name())
		return "", err
	}
	return file.Name(), nil
}

// One Encode call keeps every event it emitted until it returns, several times
// the size of a large profile, so a long top-level list goes out in slices.
const encodeSliceLength = 4096

// The mapping is drained as it is written, so the parse that follows does not
// share the heap with the whole tree.
func encodeConfigMapping(w io.Writer, mapping *yaml.Node) error {
	for i := 0; i+1 < len(mapping.Content); i += 2 {
		key, value := mapping.Content[i], mapping.Content[i+1]
		mapping.Content[i+1] = nil
		if value.Kind != yaml.SequenceNode || len(value.Content) <= encodeSliceLength {
			pair := &yaml.Node{Kind: yaml.MappingNode, Tag: "!!map", Content: []*yaml.Node{key, value}}
			if err := encodeYamlPiece(w, pair, nil); err != nil {
				return err
			}
			continue
		}
		if err := encodeYamlPiece(w, key, []byte(":\n")); err != nil {
			return err
		}
		for start := 0; start < len(value.Content); start += encodeSliceLength {
			items := value.Content[start:min(start+encodeSliceLength, len(value.Content))]
			slice := &yaml.Node{Kind: yaml.SequenceNode, Tag: "!!seq", Content: items}
			if err := encodeYamlPiece(w, slice, nil); err != nil {
				return err
			}
			clear(items)
		}
	}
	return nil
}

// Each piece is a document of its own; an end marker left between two of them
// would end config.yaml there.
func encodeYamlPiece(w io.Writer, node *yaml.Node, suffix []byte) error {
	var buffer bytes.Buffer
	encoder := yaml.NewEncoder(&buffer)
	encoder.SetIndent(2)
	if err := errors.Join(encoder.Encode(node), encoder.Close()); err != nil {
		return err
	}
	piece := bytes.TrimSuffix(buffer.Bytes(), []byte("...\n"))
	if suffix != nil {
		piece = append(bytes.TrimSuffix(piece, []byte("\n")), suffix...)
	}
	_, err := w.Write(piece)
	return err
}

// An anchor may sit in a section the overlay replaced, so every alias is
// written out in full, as the host's own encoder always did.
func inlineAliases(root *yaml.Node) {
	visited := map[*yaml.Node]struct{}{}
	var walk func(node *yaml.Node)
	walk = func(node *yaml.Node) {
		if _, seen := visited[node]; seen {
			return
		}
		if node.Anchor != "" {
			visited[node] = struct{}{}
			node.Anchor = ""
		}
		for i, child := range node.Content {
			child = resolveAlias(child)
			node.Content[i] = child
			walk(child)
		}
	}
	walk(root)
}
