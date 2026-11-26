import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

/// Deterministic prefix applied to outbounds belonging to non-primary profiles
/// so every profile's groups and nodes can coexist in the single Mihomo engine
/// without name collisions.
///
/// The primary profile (used as the rules base for "Follow Profile") keeps
/// empty prefix `''` so its native rules and selectors work unmodified.
String profileOutboundPrefix(
  Profile profile, {
  required List<Profile> allProfiles,
  required int? primaryProfileId,
}) {
  final effectivePrimary = primaryProfileId ?? allProfiles.firstOrNull?.id;
  if (effectivePrimary != null && profile.id == effectivePrimary) {
    return '';
  }
  final label = profile.realLabel.trim().isEmpty
      ? 'Profile ${profile.id}'
      : profile.realLabel.trim();
  final duplicateLabel = allProfiles.any(
    (other) =>
        other.id != profile.id &&
        other.id != effectivePrimary &&
        other.realLabel.trim() == label,
  );
  return duplicateLabel ? '[$label #${profile.id}] ' : '[$label] ';
}

/// Resolves a Mihomo outbound name (group or proxy) back to its owning profile
/// and clean display name with any multi-profile prefix stripped.
({Profile? profile, String displayName}) parsePrefixedOutbound(
  String outboundName, {
  required List<Profile> profiles,
  required int? primaryProfileId,
}) {
  final effectivePrimary = primaryProfileId ?? profiles.firstOrNull?.id;
  final prefixed = <({Profile profile, String prefix})>[];
  Profile? primary;
  for (final profile in profiles) {
    final prefix = profileOutboundPrefix(
      profile,
      allProfiles: profiles,
      primaryProfileId: effectivePrimary,
    );
    if (prefix.isEmpty) {
      primary = profile;
    } else {
      prefixed.add((profile: profile, prefix: prefix));
    }
  }
  prefixed.sort((a, b) => b.prefix.length.compareTo(a.prefix.length));
  for (final entry in prefixed) {
    if (outboundName.startsWith(entry.prefix)) {
      return (
        profile: entry.profile,
        displayName: outboundName.substring(entry.prefix.length),
      );
    }
  }
  return (profile: primary, displayName: outboundName);
}

/// Returns enabled listeners currently bound to [profile] (via `followRules`
/// on the primary profile, or via `targetProxy`).
List<CustomListener> activeListenersUsingProfile({
  required Profile profile,
  required List<Profile> profiles,
  required int? primaryProfileId,
  required List<CustomListener> listeners,
}) {
  final effectivePrimary = primaryProfileId ?? profiles.firstOrNull?.id;

  bool outboundUsesProfile(String? outboundName) {
    final raw = outboundName?.trim() ?? '';
    if (raw.isEmpty) {
      return effectivePrimary == profile.id;
    }
    if (RuleTarget.ruleTargets.contains(raw)) {
      return false;
    }
    final parsed = parsePrefixedOutbound(
      raw,
      profiles: profiles,
      primaryProfileId: effectivePrimary,
    );
    return parsed.profile?.id == profile.id;
  }

  return [
    for (final listener in listeners)
      if (listener.enabled &&
          switch (listener.targetMode) {
            ListenerTargetMode.followRules => effectivePrimary == profile.id,
            ListenerTargetMode.proxy || ListenerTargetMode.proxyWithBypass =>
              outboundUsesProfile(listener.targetProxy),
          })
        listener,
  ];
}

/// Strips [removedPrefix] when an extra profile is promoted to primary.
String? stripPromotedProfilePrefix(String? outbound, String removedPrefix) {
  if (outbound == null ||
      removedPrefix.isEmpty ||
      !outbound.startsWith(removedPrefix)) {
    return outbound;
  }
  return outbound.substring(removedPrefix.length);
}

class ProfileOutboundSection {
  final Profile? profile;
  final String title;
  final String prefix;
  final List<Group> groups;
  final List<Proxy> proxies;

  const ProfileOutboundSection({
    required this.profile,
    required this.title,
    required this.prefix,
    required this.groups,
    required this.proxies,
  });

  String displayNameOf(String outboundName) =>
      prefix.isNotEmpty && outboundName.startsWith(prefix)
      ? outboundName.substring(prefix.length)
      : outboundName;
}

/// Organizes all live Mihomo groups and proxies into per-profile sections in
/// the user's profile list order.
List<ProfileOutboundSection> groupOutboundsByProfile({
  required List<Profile> profiles,
  required int? primaryProfileId,
  required List<Group> allGroups,
}) {
  final effectivePrimary = primaryProfileId ?? profiles.firstOrNull?.id;
  final groupNames = {
    for (final group in allGroups)
      if (group.name != GroupName.GLOBAL.name) group.name,
  };

  if (profiles.isEmpty) {
    final nonGlobal = [
      for (final group in allGroups)
        if (group.name != GroupName.GLOBAL.name) group,
    ];
    final seen = <String>{};
    final proxies = <Proxy>[];
    for (final group in allGroups) {
      for (final proxy in group.all) {
        if (RuleTarget.ruleTargets.contains(proxy.name) ||
            groupNames.contains(proxy.name)) {
          continue;
        }
        if (seen.add(proxy.name)) {
          proxies.add(proxy);
        }
      }
    }
    if (nonGlobal.isEmpty && proxies.isEmpty) {
      return const [];
    }
    return [
      ProfileOutboundSection(
        profile: null,
        title: '',
        prefix: '',
        groups: nonGlobal,
        proxies: proxies,
      ),
    ];
  }

  final prefixes = <int, String>{
    for (final profile in profiles)
      profile.id: profileOutboundPrefix(
        profile,
        allProfiles: profiles,
        primaryProfileId: effectivePrimary,
      ),
  };
  final nonEmptyPrefixes = <({int id, String prefix})>[
    for (final entry in prefixes.entries)
      if (entry.value.isNotEmpty) (id: entry.key, prefix: entry.value),
  ]..sort((a, b) => b.prefix.length.compareTo(a.prefix.length));

  int ownerIdOf(String name) {
    for (final entry in nonEmptyPrefixes) {
      if (name.startsWith(entry.prefix)) {
        return entry.id;
      }
    }
    return effectivePrimary ?? profiles.first.id;
  }

  final groupsByProfile = <int, List<Group>>{
    for (final profile in profiles) profile.id: <Group>[],
  };
  final proxiesByProfile = <int, List<Proxy>>{
    for (final profile in profiles) profile.id: <Proxy>[],
  };
  final seenProxies = <int, Set<String>>{
    for (final profile in profiles) profile.id: <String>{},
  };

  for (final group in allGroups) {
    if (group.name != GroupName.GLOBAL.name) {
      final owner = ownerIdOf(group.name);
      groupsByProfile[owner]?.add(group);
    }
    for (final proxy in group.all) {
      if (RuleTarget.ruleTargets.contains(proxy.name) ||
          groupNames.contains(proxy.name)) {
        continue;
      }
      final owner = ownerIdOf(proxy.name);
      final seen = seenProxies[owner];
      if (seen != null && seen.add(proxy.name)) {
        proxiesByProfile[owner]?.add(proxy);
      }
    }
  }

  return [
    for (final profile in profiles)
      ProfileOutboundSection(
        profile: profile,
        title: profile.realLabel,
        prefix: prefixes[profile.id] ?? '',
        groups: groupsByProfile[profile.id] ?? const [],
        proxies: proxiesByProfile[profile.id] ?? const [],
      ),
  ];
}
