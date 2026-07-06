// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_form_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$transactionFormHash() => r'6acfa55d8dc48394e20853231ee0ace9dda3f547';

/// Drives the record-transaction bottom sheet. Writes to Drift first
/// (`sync_status = pending`); the home streams update optimistically.
///
/// Copied from [TransactionForm].
@ProviderFor(TransactionForm)
final transactionFormProvider =
    AutoDisposeNotifierProvider<TransactionForm, TransactionFormState>.internal(
      TransactionForm.new,
      name: r'transactionFormProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$transactionFormHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TransactionForm = AutoDisposeNotifier<TransactionFormState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
