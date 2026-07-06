import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../home/providers/home_data_providers.dart';
import '../data/user_repository.dart';

part 'user_profile_provider.g.dart';

@riverpod
UserRepository userRepository(Ref ref) {
  return UserRepository(
    ref.watch(appDatabaseProvider),
    Supabase.instance.client,
  );
}

/// The signed-in user's profile (local Drift stream).
@riverpod
Stream<UserProfilesTableData?> userProfile(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchProfile(userId);
}

/// The user's configurable daily floor (Rp). Falls back to the default until
/// the profile loads. Feeds the daily budget state thresholds.
@riverpod
int dailyFloor(Ref ref) {
  final profile = ref.watch(userProfileProvider).valueOrNull;
  return profile?.dailyFloorIdr ?? AppConstants.defaultDailyFloor;
}
