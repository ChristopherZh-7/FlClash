import 'package:fl_clash/common/arm_app_router.dart';
import 'package:fl_clash/common/listener_config.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/task.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  group('ARM64 Apps only', () {
    const config = ProcessRoutingConfig(
      enabled: true,
      rules: [
        ProcessRule(
          id: 'a',
          name: 'First',
          processes: [
            ProcessEntry(pattern: 'ChatGPT.exe'),
            ProcessEntry(pattern: 'Codex.exe'),
            ProcessEntry(pattern: 'CODEX.EXE'),
            ProcessEntry(pattern: ''),
            ProcessEntry(pattern: '*'),
            ProcessEntry(pattern: 'FlClashCore.exe'),
          ],
          targetKind: ProcessTargetKind.proxy,
          targetValue: 'A',
        ),
        ProcessRule(
          id: 'b',
          name: 'Second',
          processes: [
            ProcessEntry(
              pattern: r'C:\Bin\Two.exe',
              kind: ProcessMatchKind.path,
            ),
          ],
          targetKind: ProcessTargetKind.proxy,
          targetValue: 'B',
        ),
        ProcessRule(
          id: 'c',
          name: 'Off',
          enabled: false,
          processes: [ProcessEntry(pattern: 'Off.exe')],
        ),
        ProcessRule(
          id: 'd',
          name: 'Direct',
          targetKind: ProcessTargetKind.direct,
          processes: [ProcessEntry(pattern: 'Direct.exe')],
        ),
        ProcessRule(
          id: 'e',
          name: 'Block',
          targetKind: ProcessTargetKind.block,
          processes: [ProcessEntry(pattern: 'Block.exe')],
        ),
      ],
    );
    final yaml = buildListenerYamlPlan(
      customListeners: [],
      processRouting: armListenerRules(config),
      armRouting: true,
      reservedPorts: {37800},
      validOutbounds: {'A', 'B'},
    );
    test('separate ports, paths first, no extra apps or catch-all', () {
      final plan = AppRoutePlan.build(
        routing: config,
        custom: [],
        yaml: yaml,
        mixedPort: 7890,
      );
      expect(plan.proxies, hasLength(3));
      expect(plan.proxies.first['appNames'], [r'C:\Bin\Two.exe']);
      expect(plan.proxies.first['socks5ProxyEndpoint'], '127.0.0.1:37802');
      expect(plan.proxies[1]['appNames'], ['ChatGPT.exe', 'Codex.exe']);
      expect(plan.proxies[1]['socks5ProxyEndpoint'], '127.0.0.1:37801');
      expect(plan.proxies.last['appNames'], ['Block.exe']);
      expect(yaml.listeners.last['proxy'], 'REJECT');
      expect(
        plan.excludes,
        containsAll(['Direct.exe', 'FlClashCore.exe', 'ProxiFyre.exe']),
      );
      expect(plan.json, isNot(contains('Off.exe')));
      expect(plan.accepts([]), isFalse);
      expect(
        plan.accepts([
          for (final e in plan.listeners.entries)
            ListenerStat(
              name: e.key,
              running: true,
              address: '127.0.0.1:${e.value}',
            ),
        ]),
        isTrue,
      );
    });
    test('master off means no redirects', () {
      expect(
        AppRoutePlan.build(
          routing: config.copyWith(enabled: false),
          custom: [],
          yaml: yaml,
          mixedPort: 7890,
        ).proxies,
        isEmpty,
      );
    });
    test('missing node does not fall through to the default proxy', () {
      final missing = buildListenerYamlPlan(
        customListeners: [],
        processRouting: armListenerRules(config),
        armRouting: true,
        validOutbounds: {'B'},
      );
      expect(
        missing.listeners.any(
          (s) => s['name'] == hiddenProcessListenerName('a'),
        ),
        isFalse,
      );
      expect(missing.listeners.first['proxy'], 'B');
      expect(missing.listeners.first['port'], 37801);
    });
  });
  group('buildListenerYamlPlan', () {
    test(
      'generates multiple listeners, sub-rules, and hidden process ports',
      () {
        const listeners = [
          CustomListener(
            id: 'l1',
            name: 'Default',
            port: 7881,
            type: ProxyListenerType.mixed,
            targetMode: ListenerTargetMode.proxy,
            targetProxy: 'SG 01',
          ),
          CustomListener(
            id: 'l2',
            name: 'Split',
            port: 7882,
            allowLan: true,
            type: ProxyListenerType.mixed,
            targetMode: ListenerTargetMode.proxyWithBypass,
            targetProxy: 'US 01',
            bypassCn: true,
            rules: [
              ListenerPortRule(
                match: ListenerRuleMatch.domainSuffix,
                value: 'internal.test',
                action: ListenerRuleAction.direct,
              ),
              ListenerPortRule(
                match: ListenerRuleMatch.ipCidr,
                value: '10.0.0.0/8',
                action: ListenerRuleAction.direct,
              ),
            ],
          ),
          CustomListener(
            id: 'l3',
            name: 'Disabled',
            enabled: false,
            port: 7883,
            type: ProxyListenerType.socks,
          ),
        ];
        const routing = ProcessRoutingConfig(
          enabled: true,
          rules: [
            ProcessRule(
              id: 'aiapp_chatgpt',
              name: 'ChatGPT',
              processes: [
                ProcessEntry(
                  pattern: 'ChatGPT.exe',
                  kind: ProcessMatchKind.name,
                ),
              ],
              targetKind: ProcessTargetKind.proxy,
              targetValue: 'US 01',
              aiAppId: 'chatgpt',
            ),
          ],
        );

        final plan = buildListenerYamlPlan(
          customListeners: listeners,
          processRouting: routing,
          reservedPorts: const {7890, 37800},
          validOutbounds: const {'SG 01', 'US 01'},
        );

        expect(plan.listeners, hasLength(3));
        expect(plan.listeners[0], {
          'name': 'fl_listener_l1',
          'type': 'mixed',
          'port': 7881,
          'listen': '127.0.0.1',
          'udp': true,
          'proxy': 'SG 01',
        });
        expect(plan.listeners[1], {
          'name': 'fl_listener_l2',
          'type': 'mixed',
          'port': 7882,
          'listen': '0.0.0.0',
          'udp': true,
          'rule': '__fl_listener_l2',
        });
        expect(plan.subRules['__fl_listener_l2'], [
          'DOMAIN-SUFFIX,internal.test,DIRECT',
          'IP-CIDR,10.0.0.0/8,DIRECT,no-resolve',
          'GEOSITE,private,DIRECT',
          'GEOSITE,cn,DIRECT',
          'GEOIP,private,DIRECT,no-resolve',
          'GEOIP,CN,DIRECT,no-resolve',
          'MATCH,US 01',
        ]);
        expect(plan.hiddenRulePorts['aiapp_chatgpt'], 37801);
        expect(plan.listeners[2], {
          'name': 'fl_proc_aiapp_chatgpt',
          'type': 'socks',
          'port': 37801,
          'listen': '127.0.0.1',
          'udp': true,
          'proxy': 'US 01',
        });
      },
    );

    test(
      'omits missing outbound so profile switches never break core config',
      () {
        const listeners = [
          CustomListener(
            id: 'l1',
            name: 'Pinned',
            port: 7881,
            targetMode: ListenerTargetMode.proxy,
            targetProxy: 'DeletedNode',
          ),
        ];
        final plan = buildListenerYamlPlan(
          customListeners: listeners,
          processRouting: defaultProcessRoutingConfig,
          validOutbounds: const {'OtherNode'},
        );

        expect(plan.listeners.single, isNot(contains('proxy')));
        expect(plan.subRules, isEmpty);
      },
    );

    test(
      'default listener stays on native mixed-port in followRules and switches cleanly to listeners: when customized',
      () {
        final follow = buildListenerYamlPlan(
          customListeners: const [
            CustomListener(
              id: defaultListenerId,
              name: 'Default',
              port: 7890,
              targetMode: ListenerTargetMode.followRules,
            ),
          ],
          processRouting: defaultProcessRoutingConfig,
          defaultMixedPort: 7890,
          reservedPorts: const {7890},
        );
        expect(follow.overrideMixedPortToZero, isFalse);
        expect(follow.listeners, isEmpty);

        final pinned = buildListenerYamlPlan(
          customListeners: const [
            CustomListener(
              id: defaultListenerId,
              name: 'Default',
              port: 7890,
              targetMode: ListenerTargetMode.proxy,
              targetProxy: 'SG 01',
            ),
          ],
          processRouting: defaultProcessRoutingConfig,
          defaultMixedPort: 7890,
          defaultAllowLan: true,
          authentication: const ['user:pass'],
          reservedPorts: const {7890},
        );
        expect(pinned.overrideMixedPortToZero, isTrue);
        expect(pinned.listeners.single, {
          'name': defaultListenerId,
          'type': 'mixed',
          'port': 7890,
          'listen': '0.0.0.0',
          'udp': true,
          'users': [
            {'username': 'user', 'password': 'pass'},
          ],
          'proxy': 'SG 01',
        });

        final disabled = buildListenerYamlPlan(
          customListeners: const [
            CustomListener(
              id: defaultListenerId,
              name: 'Default',
              port: 7890,
              enabled: false,
            ),
          ],
          processRouting: defaultProcessRoutingConfig,
          defaultMixedPort: 7890,
          reservedPorts: const {7890},
        );
        expect(disabled.overrideMixedPortToZero, isTrue);
        expect(disabled.listeners, isEmpty);
        expect(
          resolveEffectiveSystemProxyPort(
            mixedPort: 7890,
            customListeners: const [
              CustomListener(
                id: defaultListenerId,
                name: 'Default',
                port: 7890,
                enabled: false,
              ),
            ],
            systemProxyListenerId: null,
          ),
          isNull,
        );
      },
    );
  });

  group('resolveEffectiveSystemProxyPort', () {
    test('uses active Mixed listener port and falls back safely', () {
      const listeners = [
        CustomListener(
          id: 'm1',
          name: 'Mixed1',
          port: 7881,
          type: ProxyListenerType.mixed,
        ),
        CustomListener(
          id: 's1',
          name: 'Socks1',
          port: 7882,
          type: ProxyListenerType.socks,
        ),
      ];
      expect(
        resolveEffectiveSystemProxyPort(
          mixedPort: 7890,
          customListeners: listeners,
          systemProxyListenerId: 'm1',
        ),
        7881,
      );
      expect(
        resolveEffectiveSystemProxyPort(
          mixedPort: 7890,
          customListeners: listeners,
          systemProxyListenerId: 's1',
        ),
        7890,
      );
    });
  });

  group('buildDesiredProcState', () {
    test('orders Path rules before Name rules and populates WFP guard paths', () {
      const routing = ProcessRoutingConfig(
        enabled: true,
        rules: [
          ProcessRule(
            id: 'r_name',
            name: 'NameRule',
            processes: [
              ProcessEntry(pattern: 'ChatGPT.exe', kind: ProcessMatchKind.name),
            ],
            targetKind: ProcessTargetKind.proxy,
            targetValue: 'US 01',
            onFault: ProcessFaultPolicy.block,
            learnedPaths: [
              r'C:\Program Files\WindowsApps\OpenAI.Codex_1.0_x64__2p2nqsd0c76g0\app\ChatGPT.exe',
              r'C:\Other\WrongName.exe',
            ],
          ),
          ProcessRule(
            id: 'r_path',
            name: 'PathRule',
            processes: [
              ProcessEntry(
                pattern: r'C:\Tools\Special\ChatGPT.exe',
                kind: ProcessMatchKind.path,
              ),
            ],
            targetKind: ProcessTargetKind.direct,
          ),
        ],
      );

      final desired = buildDesiredProcState(
        processRouting: routing,
        customListeners: const [],
        hiddenRulePorts: const {'r_name': 37800},
        mixedPort: 7890,
        coreRunning: true,
        runningProcesses: const [
          RunningProcess(
            pid: 100,
            name: 'ChatGPT.exe',
            exePath: r'D:\Apps\ChatGPT.exe',
          ),
        ],
      );

      final rules = desired['rules'] as List<Map<String, dynamic>>;
      expect(rules, hasLength(2));
      expect(rules[0]['id'], 'r_path#0');
      expect(rules[0]['kind'], 'Path');
      expect(rules[0]['action'], 'Direct');
      expect(rules[0]['guard_paths'], isEmpty);

      expect(rules[1]['id'], 'r_name#0');
      expect(rules[1]['kind'], 'Name');
      expect(rules[1]['on_fault'], 'Block');
      expect(rules[1]['action'], {
        'Proxy': {
          'kind': 'Socks5',
          'host': '127.0.0.1',
          'port': 37800,
          'username': null,
          'password': null,
        },
      });
      expect(rules[1]['guard_paths'], [
        r'C:\Program Files\WindowsApps\OpenAI.Codex_1.0_x64__2p2nqsd0c76g0\app\ChatGPT.exe',
        r'D:\Apps\ChatGPT.exe',
      ]);
    });

    test('falls back to onFault policy when core is stopped', () {
      const routing = ProcessRoutingConfig(
        enabled: true,
        rules: [
          ProcessRule(
            id: 'r1',
            name: 'Claude',
            processes: [
              ProcessEntry(pattern: 'claude.exe', kind: ProcessMatchKind.name),
            ],
            targetKind: ProcessTargetKind.defaultProxy,
            onFault: ProcessFaultPolicy.block,
          ),
        ],
      );

      final desired = buildDesiredProcState(
        processRouting: routing,
        customListeners: const [],
        hiddenRulePorts: const {},
        mixedPort: 7890,
        coreRunning: false,
      );
      final rules = desired['rules'] as List<Map<String, dynamic>>;
      expect(rules.single['action'], 'Block');
    });
  });

  group('learned paths, store remapping, conflicts, and validation', () {
    test('mergeLearnedPaths deduplicates and validates basename', () {
      const config = ProcessRoutingConfig(
        enabled: true,
        rules: [
          ProcessRule(
            id: 'r1',
            name: 'ChatGPT',
            processes: [
              ProcessEntry(pattern: 'ChatGPT.exe', kind: ProcessMatchKind.name),
            ],
            learnedPaths: [r'C:\A\ChatGPT.exe'],
          ),
        ],
      );
      final merged = mergeLearnedPaths(config, const [
        ProcLearnedPath(ruleId: 'r1#0', path: r'c:\a\chatgpt.exe'),
        ProcLearnedPath(ruleId: 'r1#0', path: r'D:\B\ChatGPT.exe'),
        ProcLearnedPath(ruleId: 'r1#0', path: r'D:\B\Other.exe'),
        ProcLearnedPath(ruleId: 'r1#0', path: r'\\server\share\ChatGPT.exe'),
      ]);
      expect(merged.rules.single.learnedPaths, [
        r'C:\A\ChatGPT.exe',
        r'D:\B\ChatGPT.exe',
      ]);
    });

    test('remapStoreLearnedPaths updates WindowsApps versioned folder', () {
      const config = ProcessRoutingConfig(
        enabled: true,
        rules: [
          ProcessRule(
            id: 'aiapp_claude',
            name: 'Claude',
            processes: [
              ProcessEntry(pattern: 'claude.exe', kind: ProcessMatchKind.name),
            ],
            learnedPaths: [
              r'C:\Program Files\WindowsApps\Claude_1.0.0.0_x64__pzs8sxrjxfjjc\app\claude.exe',
            ],
          ),
        ],
      );
      final remapped = remapStoreLearnedPaths(config, const [
        StorePackageEvent(
          fullName: 'Claude_2.0.0.0_x64__pzs8sxrjxfjjc',
          installedPath:
              r'C:\Program Files\WindowsApps\Claude_2.0.0.0_x64__pzs8sxrjxfjjc',
        ),
      ]);
      expect(remapped.rules.single.learnedPaths, [
        r'C:\Program Files\WindowsApps\Claude_2.0.0.0_x64__pzs8sxrjxfjjc\app\claude.exe',
      ]);
    });

    test('findAiAppConflicts detects overlapping manual rules only', () {
      const app = AiAppCatalogEntry(
        id: 'claude',
        name: 'Claude',
        icon: '',
        downloadUrl: 'https://claude.ai/download',
        testUrl: 'https://claude.ai',
        processes: ['claude.exe', 'cowork-svc.exe'],
      );
      const rules = [
        ProcessRule(
          id: 'aiapp_claude',
          name: 'Claude',
          processes: [
            ProcessEntry(pattern: 'claude.exe', kind: ProcessMatchKind.name),
          ],
          aiAppId: 'claude',
        ),
        ProcessRule(
          id: 'manual1',
          name: 'Manual Claude',
          processes: [
            ProcessEntry(
              pattern: r'C:\Apps\claude.exe',
              kind: ProcessMatchKind.path,
            ),
          ],
        ),
        ProcessRule(
          id: 'manual_disabled',
          name: 'Disabled',
          enabled: false,
          processes: [
            ProcessEntry(pattern: 'claude.exe', kind: ProcessMatchKind.name),
          ],
        ),
      ];
      final conflicts = findAiAppConflicts(rules, app);
      expect(conflicts.map((r) => r.id), ['manual1']);
    });

    test('validates custom listener ports and process entries', () {
      expect(
        validateCustomListener(
          const CustomListener(id: 'a', name: 'A', port: 7890),
          existing: const [],
          corePorts: const {7890},
        ),
        isNotNull,
      );
      expect(
        validateCustomListener(
          const CustomListener(id: 'a', name: 'A', port: 37805),
          existing: const [],
          corePorts: const {7890},
        ),
        isNotNull,
      );
      expect(
        validateProcessEntry(
          const ProcessEntry(pattern: 'Code.exe', kind: ProcessMatchKind.name),
        ),
        isNull,
      );
      expect(
        validateProcessEntry(
          const ProcessEntry(
            pattern: r'\\srv\share\Code.exe',
            kind: ProcessMatchKind.path,
          ),
        ),
        isNotNull,
      );
      expect(
        normalizeProcessPattern(r'"C:/Program Files/App/App.exe"'),
        r'C:\Program Files\App\App.exe',
      );
      expect(
        normalizeProcessInput('WhatsApp', ProcessMatchKind.name),
        'WhatsApp.exe',
      );
      expect(
        normalizeProcessInput('Code.exe', ProcessMatchKind.name),
        'Code.exe',
      );
      expect(
        normalizeProcessInput(r'"D:\Tools\App.exe"', ProcessMatchKind.path),
        r'D:\Tools\App.exe',
      );
    });
  });

  group('makeRealProfileTask listener injection', () {
    test(
      'injects listeners and sub-rules, and clears them in safeMode',
      () async {
        const state = MakeRealProfileState(
          profilesPath: '/profiles',
          profileId: 1,
          rawConfig: {
            'proxies': [
              {'name': 'SG 01', 'type': 'ss'},
            ],
            'rules': ['MATCH,DIRECT'],
          },
          realPatchConfig: PatchClashConfig(),
          appendSystemDns: false,
          proxyGroups: [],
          rules: [],
          addedRules: [],
          defaultUA: 'FlClash',
          customListeners: [
            CustomListener(
              id: 'l1',
              name: 'Split',
              port: 7881,
              targetMode: ListenerTargetMode.proxyWithBypass,
              targetProxy: 'SG 01',
            ),
          ],
          processRouting: ProcessRoutingConfig(
            enabled: true,
            rules: [
              ProcessRule(
                id: 'aiapp_chatgpt',
                name: 'ChatGPT',
                processes: [
                  ProcessEntry(
                    pattern: 'ChatGPT.exe',
                    kind: ProcessMatchKind.name,
                  ),
                ],
                targetKind: ProcessTargetKind.proxy,
                targetValue: 'SG 01',
              ),
            ],
          ),
        );

        final normal = await makeRealProfileTask(state);
        final parsed = loadYaml(normal.yaml) as YamlMap;
        final listeners = parsed['listeners'] as YamlList;
        expect(listeners, hasLength(system.supportsProcessRouting ? 2 : 1));
        expect((listeners[0] as YamlMap)['name'], 'fl_listener_l1');
        if (system.supportsProcessRouting) {
          expect((listeners[1] as YamlMap)['name'], 'fl_proc_aiapp_chatgpt');
        }
        if (system.usesCoreProcessRouting) {
          expect(listeners[1]['listen'], '127.0.0.1');
          expect(listeners[1]['proxy'], 'SG 01');
          expect(parsed['tun']['enable'], isFalse);
          expect(parsed['find-process-mode'], 'always');
          expect(parsed['rules'].first, 'PROCESS-NAME,ChatGPT.exe,SG 01');
        }
        final subRules = parsed['sub-rules'] as YamlMap;
        expect(subRules['__fl_listener_l1'], isNotNull);

        final safe = await makeRealProfileTask(state.copyWith(safeMode: true));
        final safeParsed = loadYaml(safe.yaml) as YamlMap;
        expect(safeParsed['listeners'], isEmpty);
        expect(
          safeParsed['rules'],
          isNot(contains('PROCESS-NAME,ChatGPT.exe,SG 01')),
        );
      },
    );

    test(
      'buildCoreProcessRules emits Path before Name, supports listener SUB-RULE and parentheses fallback',
      () {
        const listeners = [
          CustomListener(
            id: 'l1',
            name: 'Split',
            port: 7881,
            targetMode: ListenerTargetMode.proxyWithBypass,
            targetProxy: 'SG 01',
          ),
        ];
        const routing = ProcessRoutingConfig(
          enabled: true,
          rules: [
            ProcessRule(
              id: 'r_name',
              name: 'ChatGPT',
              processes: [
                ProcessEntry(
                  pattern: 'ChatGPT.exe',
                  kind: ProcessMatchKind.name,
                ),
              ],
              targetKind: ProcessTargetKind.listener,
              targetValue: 'l1',
            ),
            ProcessRule(
              id: 'r_path_paren',
              name: 'Legacy',
              processes: [
                ProcessEntry(
                  pattern: r'C:\Program Files (x86)\Legacy\app.exe',
                  kind: ProcessMatchKind.path,
                ),
              ],
              targetKind: ProcessTargetKind.listener,
              targetValue: 'l1',
            ),
            ProcessRule(
              id: 'r_block',
              name: 'Telemetry',
              processes: [
                ProcessEntry(
                  pattern: 'telemetry.exe',
                  kind: ProcessMatchKind.name,
                ),
              ],
              targetKind: ProcessTargetKind.block,
            ),
            ProcessRule(
              id: 'r_direct',
              name: 'LocalTool',
              processes: [
                ProcessEntry(
                  pattern: r'D:\Tools\sync.exe',
                  kind: ProcessMatchKind.path,
                ),
              ],
              targetKind: ProcessTargetKind.direct,
            ),
          ],
        );

        final rules = buildCoreProcessRules(
          processRouting: routing,
          customListeners: listeners,
          validOutbounds: const {'SG 01'},
          availableSubRules: {'__fl_listener_l1'},
        );
        expect(rules, [
          r'PROCESS-PATH,C:\Program Files (x86)\Legacy\app.exe,SG 01',
          r'PROCESS-PATH,D:\Tools\sync.exe,DIRECT',
          'SUB-RULE,(PROCESS-NAME,ChatGPT.exe),__fl_listener_l1',
          'PROCESS-NAME,telemetry.exe,REJECT',
        ]);
      },
    );
  });
}
