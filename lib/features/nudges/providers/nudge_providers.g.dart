// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nudge_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$nudgeRepositoryHash() => r'60a5403298142031c32b7892a819be5191a74e04';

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
String _$pendingNudgesHash() => r'6276b1bce2e63516eae28c87c928e33ae7be166a';

/// Undismissed in-app nudges (newest first). Drives the home banner.
///
/// Copied from [pendingNudges].
@ProviderFor(pendingNudges)
final pendingNudgesProvider =
    AutoDisposeStreamProvider<List<NudgeLogModel>>.internal(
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
typedef PendingNudgesRef = AutoDisposeStreamProviderRef<List<NudgeLogModel>>;
String _$topNudgeHash() => r'ee6a1310189b2f187e8e5cfdcde8f0aee998279e';

/// The highest-priority undismissed nudge to show, or null.
///
/// Copied from [topNudge].
@ProviderFor(topNudge)
final topNudgeProvider = AutoDisposeProvider<NudgeLogModel?>.internal(
  topNudge,
  name: r'topNudgeProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$topNudgeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TopNudgeRef = AutoDisposeProviderRef<NudgeLogModel?>;
String _$nudgeEngineHash() => r'cf27cea6f9e15654d33c0a680751ef7d97e45490';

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
