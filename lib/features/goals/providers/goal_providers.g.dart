// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$allGoalsHash() => r'bb56f2fde60b68dd752bd0741ddb9c541d572c49';

/// All of the user's goals (any status), newest first.
///
/// Copied from [allGoals].
@ProviderFor(allGoals)
final allGoalsProvider =
    AutoDisposeStreamProvider<List<SavingGoalsTableData>>.internal(
      allGoals,
      name: r'allGoalsProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product') ? null : _$allGoalsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AllGoalsRef = AutoDisposeStreamProviderRef<List<SavingGoalsTableData>>;
String _$goalByIdHash() => r'da3e2b43001aa5b5d4812c91314166ae1d198e55';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// A single goal by id.
///
/// Copied from [goalById].
@ProviderFor(goalById)
const goalByIdProvider = GoalByIdFamily();

/// A single goal by id.
///
/// Copied from [goalById].
class GoalByIdFamily extends Family<AsyncValue<SavingGoalsTableData?>> {
  /// A single goal by id.
  ///
  /// Copied from [goalById].
  const GoalByIdFamily();

  /// A single goal by id.
  ///
  /// Copied from [goalById].
  GoalByIdProvider call(String id) {
    return GoalByIdProvider(id);
  }

  @override
  GoalByIdProvider getProviderOverride(covariant GoalByIdProvider provider) {
    return call(provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'goalByIdProvider';
}

/// A single goal by id.
///
/// Copied from [goalById].
class GoalByIdProvider
    extends AutoDisposeStreamProvider<SavingGoalsTableData?> {
  /// A single goal by id.
  ///
  /// Copied from [goalById].
  GoalByIdProvider(String id)
    : this._internal(
        (ref) => goalById(ref as GoalByIdRef, id),
        from: goalByIdProvider,
        name: r'goalByIdProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$goalByIdHash,
        dependencies: GoalByIdFamily._dependencies,
        allTransitiveDependencies: GoalByIdFamily._allTransitiveDependencies,
        id: id,
      );

  GoalByIdProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  Override overrideWith(
    Stream<SavingGoalsTableData?> Function(GoalByIdRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: GoalByIdProvider._internal(
        (ref) => create(ref as GoalByIdRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<SavingGoalsTableData?> createElement() {
    return _GoalByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GoalByIdProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GoalByIdRef on AutoDisposeStreamProviderRef<SavingGoalsTableData?> {
  /// The parameter `id` of this provider.
  String get id;
}

class _GoalByIdProviderElement
    extends AutoDisposeStreamProviderElement<SavingGoalsTableData?>
    with GoalByIdRef {
  _GoalByIdProviderElement(super.provider);

  @override
  String get id => (origin as GoalByIdProvider).id;
}

String _$goalContributionsHash() => r'db06201f6e1f5d80c06eeec034f791025a062fe1';

/// Contributions for a goal, newest first.
///
/// Copied from [goalContributions].
@ProviderFor(goalContributions)
const goalContributionsProvider = GoalContributionsFamily();

/// Contributions for a goal, newest first.
///
/// Copied from [goalContributions].
class GoalContributionsFamily
    extends Family<AsyncValue<List<GoalContributionsTableData>>> {
  /// Contributions for a goal, newest first.
  ///
  /// Copied from [goalContributions].
  const GoalContributionsFamily();

  /// Contributions for a goal, newest first.
  ///
  /// Copied from [goalContributions].
  GoalContributionsProvider call(String goalId) {
    return GoalContributionsProvider(goalId);
  }

  @override
  GoalContributionsProvider getProviderOverride(
    covariant GoalContributionsProvider provider,
  ) {
    return call(provider.goalId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'goalContributionsProvider';
}

/// Contributions for a goal, newest first.
///
/// Copied from [goalContributions].
class GoalContributionsProvider
    extends AutoDisposeStreamProvider<List<GoalContributionsTableData>> {
  /// Contributions for a goal, newest first.
  ///
  /// Copied from [goalContributions].
  GoalContributionsProvider(String goalId)
    : this._internal(
        (ref) => goalContributions(ref as GoalContributionsRef, goalId),
        from: goalContributionsProvider,
        name: r'goalContributionsProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$goalContributionsHash,
        dependencies: GoalContributionsFamily._dependencies,
        allTransitiveDependencies:
            GoalContributionsFamily._allTransitiveDependencies,
        goalId: goalId,
      );

  GoalContributionsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.goalId,
  }) : super.internal();

  final String goalId;

  @override
  Override overrideWith(
    Stream<List<GoalContributionsTableData>> Function(
      GoalContributionsRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: GoalContributionsProvider._internal(
        (ref) => create(ref as GoalContributionsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        goalId: goalId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<GoalContributionsTableData>>
  createElement() {
    return _GoalContributionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GoalContributionsProvider && other.goalId == goalId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, goalId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GoalContributionsRef
    on AutoDisposeStreamProviderRef<List<GoalContributionsTableData>> {
  /// The parameter `goalId` of this provider.
  String get goalId;
}

class _GoalContributionsProviderElement
    extends AutoDisposeStreamProviderElement<List<GoalContributionsTableData>>
    with GoalContributionsRef {
  _GoalContributionsProviderElement(super.provider);

  @override
  String get goalId => (origin as GoalContributionsProvider).goalId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
