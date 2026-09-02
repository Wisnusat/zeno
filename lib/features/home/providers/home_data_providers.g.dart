// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$currentUserIdHash() => r'4173c6d82d4354012bae7868e0778e83f6502ecb';

/// The signed-in user's id, or `null` when logged out.
///
/// Copied from [currentUserId].
@ProviderFor(currentUserId)
final currentUserIdProvider = AutoDisposeProvider<String?>.internal(
  currentUserId,
  name: r'currentUserIdProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$currentUserIdHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CurrentUserIdRef = AutoDisposeProviderRef<String?>;
String _$categoryRepositoryHash() =>
    r'b87f62530ce168ccec4a0b42f132a4670c41ff25';

/// See also [categoryRepository].
@ProviderFor(categoryRepository)
final categoryRepositoryProvider =
    AutoDisposeProvider<CategoryRepository>.internal(
      categoryRepository,
      name: r'categoryRepositoryProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$categoryRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CategoryRepositoryRef = AutoDisposeProviderRef<CategoryRepository>;
String _$transactionRepositoryHash() =>
    r'e62032b5fa611379791e058577fafa0c3c3d936d';

/// See also [transactionRepository].
@ProviderFor(transactionRepository)
final transactionRepositoryProvider =
    AutoDisposeProvider<TransactionRepository>.internal(
      transactionRepository,
      name: r'transactionRepositoryProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$transactionRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TransactionRepositoryRef =
    AutoDisposeProviderRef<TransactionRepository>;
String _$goalRepositoryHash() => r'e3070c5f97cec43c52d0192a1c50eebcec3eff13';

/// See also [goalRepository].
@ProviderFor(goalRepository)
final goalRepositoryProvider = AutoDisposeProvider<GoalRepository>.internal(
  goalRepository,
  name: r'goalRepositoryProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$goalRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GoalRepositoryRef = AutoDisposeProviderRef<GoalRepository>;
String _$categoriesHash() => r'f335318d4b4a1588bc636bdd50da5db97b0cf274';

/// All active categories (system + user) for the signed-in user.
///
/// Copied from [categories].
@ProviderFor(categories)
final categoriesProvider =
    AutoDisposeStreamProvider<List<CategoryModel>>.internal(
      categories,
      name: r'categoriesProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$categoriesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CategoriesRef = AutoDisposeStreamProviderRef<List<CategoryModel>>;
String _$monthlyTransactionsHash() =>
    r'49fd0b05acfc400286f501151cc8c46efff21c73';

/// All of the current calendar month's transactions, newest first.
///
/// Copied from [monthlyTransactions].
@ProviderFor(monthlyTransactions)
final monthlyTransactionsProvider =
    AutoDisposeStreamProvider<List<TransactionModel>>.internal(
      monthlyTransactions,
      name: r'monthlyTransactionsProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$monthlyTransactionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MonthlyTransactionsRef =
    AutoDisposeStreamProviderRef<List<TransactionModel>>;
String _$recentTransactionsHash() =>
    r'ce6895faec427999880b608870190f9846bed5c8';

/// The 5 most recent transactions across all dates.
///
/// Copied from [recentTransactions].
@ProviderFor(recentTransactions)
final recentTransactionsProvider =
    AutoDisposeStreamProvider<List<TransactionModel>>.internal(
      recentTransactions,
      name: r'recentTransactionsProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$recentTransactionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RecentTransactionsRef =
    AutoDisposeStreamProviderRef<List<TransactionModel>>;
String _$activeSavingGoalsHash() => r'892a558529ecd64f4d7ac4faff02b26b1447197a';

/// Active saving goals (used to reserve money from the daily budget).
///
/// Copied from [activeSavingGoals].
@ProviderFor(activeSavingGoals)
final activeSavingGoalsProvider =
    AutoDisposeStreamProvider<List<SavingGoalModel>>.internal(
      activeSavingGoals,
      name: r'activeSavingGoalsProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$activeSavingGoalsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveSavingGoalsRef =
    AutoDisposeStreamProviderRef<List<SavingGoalModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
