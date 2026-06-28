// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'balance_summary_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$balanceSummaryHash() => r'a7c7635889a20cfd0af43d1687332f0cf981f1c7';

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
String _$topCategoriesHash() => r'f5387ba38ae2265a85f54ebe3c98c0f5f4cb28fe';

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
