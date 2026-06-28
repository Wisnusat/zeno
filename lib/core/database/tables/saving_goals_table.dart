import 'package:drift/drift.dart';

/// User's savings targets.
///
/// `monthly_target_idr` is automatically subtracted from the daily budget
/// calculation as a "reserve". `current_amount_idr` is updated when a
/// goal contribution is inserted.
///
/// See: documentation/zeno_database_erd.md → saving_goals
class SavingGoalsTable extends Table {
  @override
  String get tableName => 'saving_goals';

  TextColumn get id => text()();

  /// FK → auth.users.
  TextColumn get userId => text()();

  /// 1–100 characters.
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// > 0. Total goal in IDR.
  IntColumn get targetAmountIdr => integer()();

  /// ≥ 0. Updated via contributions.
  IntColumn get currentAmountIdr =>
      integer().withDefault(const Constant(0))();

  /// > 0. Reserved from daily budget calculation.
  IntColumn get monthlyTargetIdr => integer()();

  /// Optional target completion date.
  DateTimeColumn get deadline => dateTime().nullable()();

  /// `active` | `completed` | `paused`.
  TextColumn get status =>
      text().withDefault(const Constant('active'))();

  /// Display emoji for the goal.
  TextColumn get emoji => text().withDefault(const Constant('🎯'))();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// Soft delete.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
