// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_bootstrap_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$appBootstrapHash() => r'd96949f83025211ee54004408d65ab72a76ac41a';

/// Fire-and-forget bootstrap: whenever a user is signed in, make sure their
/// `users/{uid}` profile doc exists and the system categories are seeded.
///
/// `signInWithEmail` / `signUp` already call `ensureProfile()`, but this covers
/// a returning user who was already signed in at cold start (or a prior attempt
/// that failed mid-way). Watch it once high in the widget tree.
///
/// Copied from [appBootstrap].
@ProviderFor(appBootstrap)
final appBootstrapProvider = FutureProvider<void>.internal(
  appBootstrap,
  name: r'appBootstrapProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$appBootstrapHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AppBootstrapRef = FutureProviderRef<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
