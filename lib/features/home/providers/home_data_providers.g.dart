// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$currentUserIdHash() => r'9cf054843ce14026624a6e2145b887ab5165fec7';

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
    r'eec1302c6930c9d6c6651fdefd529f75bbfa5fdb';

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
    r'2588f9d8a67e7a7ba5b93257b0d0b4ff5e917831';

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
String _$goalRepositoryHash() => r'e06670630f4bd6cf7e526fef789c9c2b5e13bf42';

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
String _$ensureCategoriesSeededHash() =>
    r'dc7b5ff54ee0ba8207f1ce7495d781f788b571fc';

/// Seeds the system categories once. Read by the home screen on first build.
///
/// Copied from [ensureCategoriesSeeded].
@ProviderFor(ensureCategoriesSeeded)
final ensureCategoriesSeededProvider = AutoDisposeFutureProvider<void>.internal(
  ensureCategoriesSeeded,
  name: r'ensureCategoriesSeededProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$ensureCategoriesSeededHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef EnsureCategoriesSeededRef = AutoDisposeFutureProviderRef<void>;
String _$categoriesHash() => r'84b02d5d7f360efe3bc2847f8d1b9d845ec0a155';

/// All active categories (system + user) for the signed-in user.
///
/// Copied from [categories].
@ProviderFor(categories)
final categoriesProvider =
    AutoDisposeStreamProvider<List<CategoriesTableData>>.internal(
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
typedef CategoriesRef = AutoDisposeStreamProviderRef<List<CategoriesTableData>>;
String _$monthlyTransactionsHash() =>
    r'73e4d010f2ea91e93c730745e8ced65ae608e570';

/// All of the current calendar month's transactions, newest first.
///
/// Copied from [monthlyTransactions].
@ProviderFor(monthlyTransactions)
final monthlyTransactionsProvider =
    AutoDisposeStreamProvider<List<TransactionsTableData>>.internal(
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
    AutoDisposeStreamProviderRef<List<TransactionsTableData>>;
String _$recentTransactionsHash() =>
    r'2883c37951fcd110a28993dc997669f8580fc068';

/// The 5 most recent transactions across all dates.
///
/// Copied from [recentTransactions].
@ProviderFor(recentTransactions)
final recentTransactionsProvider =
    AutoDisposeStreamProvider<List<TransactionsTableData>>.internal(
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
    AutoDisposeStreamProviderRef<List<TransactionsTableData>>;
String _$activeSavingGoalsHash() => r'd4b9c7c7b8ef4fff54d088a76dfc794275f34ca4';

/// Active saving goals (used to reserve money from the daily budget).
///
/// Copied from [activeSavingGoals].
@ProviderFor(activeSavingGoals)
final activeSavingGoalsProvider =
    AutoDisposeStreamProvider<List<SavingGoalsTableData>>.internal(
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
    AutoDisposeStreamProviderRef<List<SavingGoalsTableData>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
