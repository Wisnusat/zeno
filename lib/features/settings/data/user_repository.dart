import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/collection_refs.dart';
import '../../../core/models/models.dart';

/// Read/update the signed-in user's profile doc (`users/{uid}`).
///
/// Reads stream from Firestore's local cache (offline-first); writes are
/// optimistic and queue while offline.
class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  /// Watch the profile doc.
  Stream<UserProfileModel?> watchProfile(String userId) {
    return userDoc(_db, userId).snapshots().map(
          (d) => d.exists ? UserProfileModel.fromDoc(d) : null,
        );
  }

  /// Update editable profile fields.
  Future<void> updateProfile({
    required String userId,
    String? displayName,
    int? paydayDay,
    int? dailyFloorIdr,
    int? monthlyIncomeIdr,
  }) {
    final patch = <String, dynamic>{
      if (displayName != null) 'displayName': displayName,
      if (paydayDay != null) 'paydayDay': paydayDay,
      if (dailyFloorIdr != null) 'dailyFloorIdr': dailyFloorIdr,
      if (monthlyIncomeIdr != null) 'monthlyIncomeIdr': monthlyIncomeIdr,
    };
    if (patch.isEmpty) return Future.value();
    patch['updatedAt'] = Timestamp.now();
    return userDoc(_db, userId).set(patch, SetOptions(merge: true));
  }
}
