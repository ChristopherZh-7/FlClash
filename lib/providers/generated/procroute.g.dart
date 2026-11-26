// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../procroute.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(procRouteBridge)
final procRouteBridgeProvider = ProcRouteBridgeProvider._();

final class ProcRouteBridgeProvider
    extends
        $FunctionalProvider<ProcRouteBridge, ProcRouteBridge, ProcRouteBridge>
    with $Provider<ProcRouteBridge> {
  ProcRouteBridgeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'procRouteBridgeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$procRouteBridgeHash();

  @$internal
  @override
  $ProviderElement<ProcRouteBridge> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProcRouteBridge create(Ref ref) {
    return procRouteBridge(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProcRouteBridge value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProcRouteBridge>(value),
    );
  }
}

String _$procRouteBridgeHash() => r'606a74f3b97fb0f8db5c0cc56d6454c87afd8da5';

@ProviderFor(ListenerStats)
final listenerStatsProvider = ListenerStatsProvider._();

final class ListenerStatsProvider
    extends $NotifierProvider<ListenerStats, Map<String, ListenerStat>> {
  ListenerStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'listenerStatsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$listenerStatsHash();

  @$internal
  @override
  ListenerStats create() => ListenerStats();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, ListenerStat> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, ListenerStat>>(value),
    );
  }
}

String _$listenerStatsHash() => r'6bd5f602334b23c89774e8d6d4cc0992bb93949e';

abstract class _$ListenerStats extends $Notifier<Map<String, ListenerStat>> {
  Map<String, ListenerStat> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<Map<String, ListenerStat>, Map<String, ListenerStat>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, ListenerStat>, Map<String, ListenerStat>>,
              Map<String, ListenerStat>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ProcRouteSnapshot)
final procRouteSnapshotProvider = ProcRouteSnapshotProvider._();

final class ProcRouteSnapshotProvider
    extends $NotifierProvider<ProcRouteSnapshot, ProcSyncSnapshot> {
  ProcRouteSnapshotProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'procRouteSnapshotProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$procRouteSnapshotHash();

  @$internal
  @override
  ProcRouteSnapshot create() => ProcRouteSnapshot();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProcSyncSnapshot value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProcSyncSnapshot>(value),
    );
  }
}

String _$procRouteSnapshotHash() => r'b5497652c9189e3a358c6e45503a7e5353eba4ea';

abstract class _$ProcRouteSnapshot extends $Notifier<ProcSyncSnapshot> {
  ProcSyncSnapshot build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProcSyncSnapshot, ProcSyncSnapshot>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProcSyncSnapshot, ProcSyncSnapshot>,
              ProcSyncSnapshot,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(RunningProcesses)
final runningProcessesProvider = RunningProcessesProvider._();

final class RunningProcessesProvider
    extends $NotifierProvider<RunningProcesses, List<RunningProcess>> {
  RunningProcessesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'runningProcessesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$runningProcessesHash();

  @$internal
  @override
  RunningProcesses create() => RunningProcesses();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<RunningProcess> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<RunningProcess>>(value),
    );
  }
}

String _$runningProcessesHash() => r'b15c24a95adbfc648b53490c521ea2e9f906f3d8';

abstract class _$RunningProcesses extends $Notifier<List<RunningProcess>> {
  List<RunningProcess> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<RunningProcess>, List<RunningProcess>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<RunningProcess>, List<RunningProcess>>,
              List<RunningProcess>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(aiAppsCatalog)
final aiAppsCatalogProvider = AiAppsCatalogProvider._();

final class AiAppsCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AiAppCatalogEntry>>,
          List<AiAppCatalogEntry>,
          FutureOr<List<AiAppCatalogEntry>>
        >
    with
        $FutureModifier<List<AiAppCatalogEntry>>,
        $FutureProvider<List<AiAppCatalogEntry>> {
  AiAppsCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiAppsCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiAppsCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<AiAppCatalogEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AiAppCatalogEntry>> create(Ref ref) {
    return aiAppsCatalog(ref);
  }
}

String _$aiAppsCatalogHash() => r'bfbb417a5a226aae0fc43ab7b4b7cd139e329b52';

@ProviderFor(AiAppsDetect)
final aiAppsDetectProvider = AiAppsDetectProvider._();

final class AiAppsDetectProvider
    extends $NotifierProvider<AiAppsDetect, Map<String, AiAppDetectResult>> {
  AiAppsDetectProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiAppsDetectProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiAppsDetectHash();

  @$internal
  @override
  AiAppsDetect create() => AiAppsDetect();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, AiAppDetectResult> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, AiAppDetectResult>>(
        value,
      ),
    );
  }
}

String _$aiAppsDetectHash() => r'8d86756ff4f4d6abb1368bce80e684b7dd6f5b4d';

abstract class _$AiAppsDetect
    extends $Notifier<Map<String, AiAppDetectResult>> {
  Map<String, AiAppDetectResult> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              Map<String, AiAppDetectResult>,
              Map<String, AiAppDetectResult>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<String, AiAppDetectResult>,
                Map<String, AiAppDetectResult>
              >,
              Map<String, AiAppDetectResult>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ProcRouteTestingKeys)
final procRouteTestingKeysProvider = ProcRouteTestingKeysProvider._();

final class ProcRouteTestingKeysProvider
    extends $NotifierProvider<ProcRouteTestingKeys, Set<String>> {
  ProcRouteTestingKeysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'procRouteTestingKeysProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$procRouteTestingKeysHash();

  @$internal
  @override
  ProcRouteTestingKeys create() => ProcRouteTestingKeys();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$procRouteTestingKeysHash() =>
    r'941659c2108eddb538f81ea9fdaa142d40e2183e';

abstract class _$ProcRouteTestingKeys extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ProcRouteAction)
final procRouteActionProvider = ProcRouteActionProvider._();

final class ProcRouteActionProvider
    extends $NotifierProvider<ProcRouteAction, void> {
  ProcRouteActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'procRouteActionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$procRouteActionHash();

  @$internal
  @override
  ProcRouteAction create() => ProcRouteAction();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$procRouteActionHash() => r'e131252330becc67a349fe213c2fe36911a60877';

abstract class _$ProcRouteAction extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
