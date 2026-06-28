import 'package:drift/drift.dart';

/// Records every nudge sent (push or in-app).
///
/// Used for frequency caps and analytics. Read-only in the Flutter app
/// (edge functions write via service role key).
///
/// See: documentation/zeno_database_erd.md → nudge_log
class NudgeLogTable extends Table {
  @override
  String get tableName => 'nudge_log';

  TextColumn get id => text()();

  /// FK → auth.users.
  TextColumn get userId => text()();

  /// One of the 8 nudge types (stored as text).
  TextColumn get nudgeType => text()();

  /// Context data (JSON string). e.g. `{ "category_id": "...", "pct": 85 }`.
  TextColumn get payload => text().nullable()();

  /// `push` or `in_app`.
  TextColumn get deliveredVia =>
      text().withDefault(const Constant('push'))();

  /// Set when user dismisses. NULL = not yet seen.
  DateTimeColumn get dismissedAt => dateTime().nullable()();

  /// When nudge was sent/shown.
  DateTimeColumn get sentAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
