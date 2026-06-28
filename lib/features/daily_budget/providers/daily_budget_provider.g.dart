// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_budget_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dailyBudgetHash() => r'0864bca37ca2bc0dd84724ece5f6b1232884af8d';

/// `dailyBudget = (balance - reservedForGoals) / daysRemaining`, clamped ≥ 0.
///
/// Reads the active saving goals for the goal reserve and the balance summary
/// for the current balance + days remaining. Floor is the user's configurable
/// daily floor (default Rp 50.000).
///
/// Copied from [dailyBudget].
@ProviderFor(dailyBudget)
final dailyBudgetProvider = AutoDisposeProvider<DailyBudgetInfo>.internal(
  dailyBudget,
  name: r'dailyBudgetProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$dailyBudgetHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DailyBudgetRef = AutoDisposeProviderRef<DailyBudgetInfo>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
