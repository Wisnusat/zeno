// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$userRepositoryHash() => r'903a54c1b6748a7f5b42f6eca36def30db027a8c';

/// See also [userRepository].
@ProviderFor(userRepository)
final userRepositoryProvider = AutoDisposeProvider<UserRepository>.internal(
  userRepository,
  name: r'userRepositoryProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$userRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UserRepositoryRef = AutoDisposeProviderRef<UserRepository>;
String _$userProfileHash() => r'b6d69a7dac2ff659b713e208fb205ea3994edd06';

/// The signed-in user's profile (local Drift stream).
///
/// Copied from [userProfile].
@ProviderFor(userProfile)
final userProfileProvider =
    AutoDisposeStreamProvider<UserProfilesTableData?>.internal(
      userProfile,
      name: r'userProfileProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$userProfileHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UserProfileRef = AutoDisposeStreamProviderRef<UserProfilesTableData?>;
String _$dailyFloorHash() => r'ec96bed40c16188f689eb0c7b67ac0483e0a2115';

/// The user's configurable daily floor (Rp). Falls back to the default until
/// the profile loads. Feeds the daily budget state thresholds.
///
/// Copied from [dailyFloor].
@ProviderFor(dailyFloor)
final dailyFloorProvider = AutoDisposeProvider<int>.internal(
  dailyFloor,
  name: r'dailyFloorProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$dailyFloorHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DailyFloorRef = AutoDisposeProviderRef<int>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
