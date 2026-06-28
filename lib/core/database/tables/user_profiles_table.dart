import 'package:drift/drift.dart';

/// User profile extension table — one-to-one with `auth.users`.
///
/// Mirrors Supabase `user_profiles` table. Auto-created on signup via trigger.
/// See: documentation/zeno_database_erd.md → user_profiles
class UserProfilesTable extends Table {
  @override
  String get tableName => 'user_profiles';

  /// PK — same UUID as `auth.users.id`.
  TextColumn get id => text()();

  TextColumn get displayName => text().nullable()();

  /// Day of month salary arrives (1–31).
  IntColumn get paydayDay => integer().withDefault(const Constant(1))();

  /// Threshold for "tight" nudge. User-configurable. Default Rp 50,000.
  IntColumn get dailyFloorIdr =>
      integer().withDefault(const Constant(50000))();

  /// Used when no transaction income exists yet.
  IntColumn get monthlyIncomeIdr =>
      integer().withDefault(const Constant(0))();

  /// For `intl` formatting. Default `id_ID`.
  TextColumn get currencyLocale =>
      text().withDefault(const Constant('id_ID'))();

  /// For nudge delivery time checks.
  TextColumn get timezone =>
      text().withDefault(const Constant('Asia/Jakarta'))();

  /// Firebase Cloud Messaging device token.
  TextColumn get fcmToken => text().nullable()();

  /// Controls onboarding redirect.
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// Soft delete.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
