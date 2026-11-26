import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'profileOutboundPrefix leaves primary empty and disambiguates duplicates',
    () {
      final p1 = Profile.normal(label: '雷霆').copyWith(id: 1);
      final p2 = Profile.normal(label: '星辰').copyWith(id: 2);
      final p3 = Profile.normal(label: '星辰').copyWith(id: 3);
      final all = [p1, p2, p3];

      expect(
        profileOutboundPrefix(p1, allProfiles: all, primaryProfileId: 1),
        '',
      );
      expect(
        profileOutboundPrefix(p2, allProfiles: all, primaryProfileId: 1),
        '[星辰 #2] ',
      );
      expect(
        profileOutboundPrefix(p3, allProfiles: all, primaryProfileId: 1),
        '[星辰 #3] ',
      );
    },
  );

  test(
    'groupOutboundsByProfile groups groups and standalone nodes per profile',
    () {
      final p1 = Profile.normal(label: '雷霆').copyWith(id: 1);
      final p2 = Profile.normal(label: '星辰').copyWith(id: 2);
      final all = [p1, p2];

      const groups = [
        Group(
          name: 'Proxy',
          type: GroupType.Selector,
          now: 'HK 01',
          all: [
            Proxy(name: 'HK 01', type: 'Vless'),
            Proxy(name: 'DIRECT', type: 'Direct'),
          ],
        ),
        Group(
          name: '[星辰] Proxies',
          type: GroupType.Selector,
          now: '[星辰] JP 01',
          all: [
            Proxy(name: '[星辰] JP 01', type: 'Trojan'),
            Proxy(name: 'DIRECT', type: 'Direct'),
          ],
        ),
        Group(
          name: 'GLOBAL',
          type: GroupType.Selector,
          now: 'Proxy',
          all: [
            Proxy(name: 'Proxy', type: 'Selector'),
            Proxy(name: '[星辰] Proxies', type: 'Selector'),
            Proxy(name: 'HK 01', type: 'Vless'),
            Proxy(name: '[星辰] JP 01', type: 'Trojan'),
            Proxy(name: '[星辰] Standalone US', type: 'Shadowsocks'),
          ],
        ),
      ];

      final sections = groupOutboundsByProfile(
        profiles: all,
        primaryProfileId: 1,
        allGroups: groups,
      );

      expect(sections, hasLength(2));
      expect(sections[0].title, '雷霆');
      expect(sections[0].groups.map((g) => g.name), ['Proxy']);
      expect(sections[0].proxies.map((p) => p.name), ['HK 01']);

      expect(sections[1].title, '星辰');
      expect(sections[1].groups.map((g) => g.name), ['[星辰] Proxies']);
      expect(
        sections[1].proxies.map((p) => sections[1].displayNameOf(p.name)),
        ['JP 01', 'Standalone US'],
      );

      final parsed = parsePrefixedOutbound(
        '[星辰] JP 01',
        profiles: all,
        primaryProfileId: 1,
      );
      expect(parsed.profile?.id, 2);
      expect(parsed.displayName, 'JP 01');
    },
  );

  test(
    'activeListenersUsingProfile identifies enabled listeners bound to primary or extra profiles',
    () {
      final p1 = Profile.normal(label: 'Nexitally').copyWith(id: 1);
      final p2 = Profile.normal(label: '雷霆').copyWith(id: 2);
      final all = [p1, p2];

      const listeners = [
        CustomListener(
          id: defaultListenerId,
          name: 'Default listener',
          enabled: true,
          port: 7890,
          targetMode: ListenerTargetMode.followRules,
        ),
        CustomListener(
          id: 'l_lt',
          name: '奶昔',
          enabled: true,
          port: 7882,
          targetMode: ListenerTargetMode.proxyWithBypass,
          targetProxy: '[雷霆] [实验] 新加坡',
        ),
        CustomListener(
          id: 'l_off',
          name: 'Disabled',
          enabled: false,
          port: 7883,
          targetMode: ListenerTargetMode.proxy,
          targetProxy: '[雷霆] [实验] 香港 01',
        ),
        CustomListener(
          id: 'l_direct',
          name: 'Direct',
          enabled: true,
          port: 7884,
          targetMode: ListenerTargetMode.proxy,
          targetProxy: 'DIRECT',
        ),
      ];

      final p1Users = activeListenersUsingProfile(
        profile: p1,
        profiles: all,
        primaryProfileId: 1,
        listeners: listeners,
      );
      expect(p1Users.map((l) => l.name), ['Default listener']);

      final p2Users = activeListenersUsingProfile(
        profile: p2,
        profiles: all,
        primaryProfileId: 1,
        listeners: listeners,
      );
      expect(p2Users.map((l) => l.name), ['奶昔']);

      expect(stripPromotedProfilePrefix('[雷霆] [实验] 新加坡', '[雷霆] '), '[实验] 新加坡');
      expect(stripPromotedProfilePrefix('DIRECT', '[雷霆] '), 'DIRECT');
    },
  );
}
