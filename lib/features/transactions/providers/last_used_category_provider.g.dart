// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_used_category_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$lastUsedCategoryHash() => r'7bceb6ca15e4e490c81252839bab889e44aa80a8';

/// Persists the last category used when recording a transaction, so the record
/// sheet can pre-select it across sessions.
///
/// Copied from [LastUsedCategory].
@ProviderFor(LastUsedCategory)
final lastUsedCategoryProvider =
    AutoDisposeAsyncNotifierProvider<LastUsedCategory, String?>.internal(
      LastUsedCategory.new,
      name: r'lastUsedCategoryProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$lastUsedCategoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$LastUsedCategory = AutoDisposeAsyncNotifier<String?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
