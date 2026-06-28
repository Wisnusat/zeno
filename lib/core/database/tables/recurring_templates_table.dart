import 'package:drift/drift.dart';

/// Recurring income or expense templates.
///
/// On the user's payday (or 1st of month), the app prompts to confirm
/// and batch-insert from active templates.
///
/// See: documentation/zeno_database_erd.md → recurring_templates
class RecurringTemplatesTable extends Table {
  @override
  String get tableName => 'recurring_templates';

  TextColumn get id => text()();

  /// FK → auth.users.
  TextColumn get userId => text()();

  /// > 0, ≤ 999,999,999.
  IntColumn get amountIdr => integer()();

  /// `income` | `expense` | `goal_contribution`.
  TextColumn get type => text()();

  /// FK → categories.
  TextColumn get categoryId => text()();

  /// Optional. Max 100 chars.
  TextColumn get note => text().nullable()();

  /// Day of month to trigger the prompt (1–31).
  IntColumn get dayOfMonth => integer()();

  /// Inactive templates are ignored by the batch confirm flow.
  BoolColumn get isActive =>
      boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// Soft delete.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
