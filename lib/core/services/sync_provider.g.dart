// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$syncServiceHash() => r'10886b6fde941a9eb263f26564d2cbf17b8ec44d';

/// The app-wide [SyncService]. Kept alive for the session.
///
/// Copied from [syncService].
@ProviderFor(syncService)
final syncServiceProvider = Provider<SyncService>.internal(
  syncService,
  name: r'syncServiceProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$syncServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SyncServiceRef = ProviderRef<SyncService>;
String _$pendingSyncCountHash() => r'12454ffd01b9438a84c0d9d9e2a8e43fcf498fb4';

/// Number of transactions still waiting to sync (`sync_status = pending`).
///
/// Copied from [pendingSyncCount].
@ProviderFor(pendingSyncCount)
final pendingSyncCountProvider = AutoDisposeStreamProvider<int>.internal(
  pendingSyncCount,
  name: r'pendingSyncCountProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$pendingSyncCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PendingSyncCountRef = AutoDisposeStreamProviderRef<int>;
String _$conflictCountHash() => r'0e37bbbd380635a238a727ee7a385753040e4bd9';

/// Whether any transactions are in a conflict state.
///
/// Copied from [conflictCount].
@ProviderFor(conflictCount)
final conflictCountProvider = AutoDisposeStreamProvider<int>.internal(
  conflictCount,
  name: r'conflictCountProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$conflictCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ConflictCountRef = AutoDisposeStreamProviderRef<int>;
String _$lastSyncedAtHash() => r'b99afd5e63a449413f5c90b0be203be392b9a48f';

/// Timestamp of the last successful sync. Re-reads whenever a sync happens
/// (it depends on the pending count, which changes on every flush).
///
/// Copied from [lastSyncedAt].
@ProviderFor(lastSyncedAt)
final lastSyncedAtProvider = AutoDisposeFutureProvider<DateTime?>.internal(
  lastSyncedAt,
  name: r'lastSyncedAtProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$lastSyncedAtHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LastSyncedAtRef = AutoDisposeFutureProviderRef<DateTime?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
