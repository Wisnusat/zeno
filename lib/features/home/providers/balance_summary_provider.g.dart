// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'balance_summary_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$balanceSummaryHash() => r'2fd57fa676db094a645504ad6a34bb5cba5b7575';

/// Derives the balance card state + message from this month's transactions.
///
/// Copied from [balanceSummary].
@ProviderFor(balanceSummary)
final balanceSummaryProvider = AutoDisposeProvider<BalanceSummary>.internal(
  balanceSummary,
  name: r'balanceSummaryProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$balanceSummaryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BalanceSummaryRef = AutoDisposeProviderRef<BalanceSummary>;
String _$topCategoriesHash() => r'5c2f47dc990616586053e1d496afed597e904115';

/// Top 3 expense categories for the current month, sorted by spend desc.
///
/// Copied from [topCategories].
@ProviderFor(topCategories)
final topCategoriesProvider = AutoDisposeProvider<List<TopCategory>>.internal(
  topCategories,
  name: r'topCategoriesProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$topCategoriesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TopCategoriesRef = AutoDisposeProviderRef<List<TopCategory>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
