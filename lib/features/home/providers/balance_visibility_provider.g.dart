// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'balance_visibility_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$balanceHiddenHash() => r'761a259c79edfc6578747d2e3f28899ebf1a5edf';

/// Whether the balance amounts are masked (`Rp ••••`). Persisted across sessions.
///
/// Copied from [BalanceHidden].
@ProviderFor(BalanceHidden)
final balanceHiddenProvider =
    AutoDisposeNotifierProvider<BalanceHidden, bool>.internal(
      BalanceHidden.new,
      name: r'balanceHiddenProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$balanceHiddenHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BalanceHidden = AutoDisposeNotifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
