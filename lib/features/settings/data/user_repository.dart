import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';

/// Read/update the signed-in user's profile.
///
/// Reads come from local Drift (offline-first); writes update Drift immediately
/// and push to Supabase best-effort.
class UserRepository {
  UserRepository(this._db, this._client);

  final AppDatabase _db;
  final SupabaseClient _client;

  /// Watch the local profile row.
  Stream<UserProfilesTableData?> watchProfile(String userId) {
    return (_db.select(_db.userProfilesTable)
          ..where((p) => p.id.equals(userId))
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Update editable profile fields. Writes Drift first, then Supabase.
  Future<void> updateProfile({
    required String userId,
    String? displayName,
    int? paydayDay,
    int? dailyFloorIdr,
    int? monthlyIncomeIdr,
  }) async {
    final now = DateTime.now();

    await (_db.update(_db.userProfilesTable)
          ..where((p) => p.id.equals(userId)))
        .write(
      UserProfilesTableCompanion(
        displayName:
            displayName == null ? const Value.absent() : Value(displayName),
        paydayDay: paydayDay == null ? const Value.absent() : Value(paydayDay),
        dailyFloorIdr:
            dailyFloorIdr == null ? const Value.absent() : Value(dailyFloorIdr),
        monthlyIncomeIdr: monthlyIncomeIdr == null
            ? const Value.absent()
            : Value(monthlyIncomeIdr),
        updatedAt: Value(now),
      ),
    );

    final patch = <String, dynamic>{
      if (displayName != null) 'display_name': displayName,
      if (paydayDay != null) 'payday_day': paydayDay,
      if (dailyFloorIdr != null) 'daily_floor_idr': dailyFloorIdr,
      if (monthlyIncomeIdr != null) 'monthly_income_idr': monthlyIncomeIdr,
    };
    if (patch.isEmpty) return;
    try {
      await _client.from('user_profiles').update(patch).eq('id', userId);
    } catch (_) {
      // Best-effort — the next full sync can reconcile.
    }
  }
}
