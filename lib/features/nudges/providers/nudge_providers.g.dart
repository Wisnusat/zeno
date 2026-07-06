// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nudge_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$nudgeRepositoryHash() => r'004b7b4799a5c3505020217f42e20f43bb7aa643';

/// See also [nudgeRepository].
@ProviderFor(nudgeRepository)
final nudgeRepositoryProvider = AutoDisposeProvider<NudgeRepository>.internal(
  nudgeRepository,
  name: r'nudgeRepositoryProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$nudgeRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef NudgeRepositoryRef = AutoDisposeProviderRef<NudgeRepository>;
String _$pendingNudgesHash() => r'b23d8915b07cd57c288ac87c74f83049c9997ec7';

/// Undismissed in-app nudges (newest first). Drives the home banner.
///
/// Copied from [pendingNudges].
@ProviderFor(pendingNudges)
final pendingNudgesProvider =
    AutoDisposeStreamProvider<List<NudgeLogTableData>>.internal(
      pendingNudges,
      name: r'pendingNudgesProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$pendingNudgesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PendingNudgesRef =
    AutoDisposeStreamProviderRef<List<NudgeLogTableData>>;
String _$topNudgeHash() => r'2abaa1be48e752082f5e216cbb03f1b0360c1958';

/// The highest-priority undismissed nudge to show, or null.
///
/// Copied from [topNudge].
@ProviderFor(topNudge)
final topNudgeProvider = AutoDisposeProvider<NudgeLogTableData?>.internal(
  topNudge,
  name: r'topNudgeProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$topNudgeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TopNudgeRef = AutoDisposeProviderRef<NudgeLogTableData?>;
String _$nudgeEngineHash() => r'1f990bb5e78d2c518c42329175c27bda83bad60b';

/// Evaluates nudge triggers on every transaction save and logs at most one
/// (highest priority) in-app nudge, respecting frequency caps.
///
/// Copied from [NudgeEngine].
@ProviderFor(NudgeEngine)
final nudgeEngineProvider =
    AutoDisposeNotifierProvider<NudgeEngine, bool>.internal(
      NudgeEngine.new,
      name: r'nudgeEngineProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$nudgeEngineHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$NudgeEngine = AutoDisposeNotifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
