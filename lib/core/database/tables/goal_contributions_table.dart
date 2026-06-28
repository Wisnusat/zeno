import 'package:drift/drift.dart';

/// Each deposit toward a saving goal.
///
/// Inserting a row should trigger an update to
/// `saving_goals.current_amount_idr` (recalculate as SUM of contributions).
///
/// See: documentation/zeno_database_erd.md → goal_contributions
class GoalContributionsTable extends Table {
  @override
  String get tableName => 'goal_contributions';

  TextColumn get id => text()();

  /// FK → saving_goals.
  TextColumn get goalId => text()();

  /// FK → auth.users.
  TextColumn get userId => text()();

  /// > 0.
  IntColumn get amountIdr => integer()();

  /// User-selected contribution date.
  DateTimeColumn get contributedAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// Optional. Max 100 chars.
  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
