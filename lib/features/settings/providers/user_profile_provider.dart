import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/firestore/firestore_provider.dart';
import '../../../core/models/models.dart';
import '../../home/providers/home_data_providers.dart';
import '../data/user_repository.dart';

part 'user_profile_provider.g.dart';

@riverpod
UserRepository userRepository(Ref ref) {
  return UserRepository(ref.watch(firestoreProvider));
}

/// The signed-in user's profile (Firestore stream).
@riverpod
Stream<UserProfileModel?> userProfile(Ref ref) {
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
