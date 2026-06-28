import 'package:drift/drift.dart';

/// The core financial ledger.
///
/// All monetary values stored as integer IDR (BIGINT). Never float.
/// `transaction_date` is a DATE representing the user-selected day, not the
/// creation timestamp.
///
/// See: documentation/zeno_database_erd.md → transactions
class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get id => text()();

  /// FK → auth.users. NOT NULL.
  TextColumn get userId => text()();

  /// > 0, ≤ 999,999,999. Stored as integer IDR.
  IntColumn get amountIdr => integer()();

  /// `income` | `expense` | `goal_contribution`. Stored as text for Drift.
  TextColumn get type => text()();

  /// FK → categories.
  TextColumn get categoryId => text()();

  /// Optional. Max 100 chars.
  TextColumn get note => text().nullable()();

  /// User-selected date (not server timestamp). Stored as DATE.
  DateTimeColumn get transactionDate => dateTime()();

  /// Flagged if generated from a recurring template.
  BoolColumn get isRecurring =>
      boolean().withDefault(const Constant(false))();

  /// FK → recurring_templates. ON DELETE SET NULL.
  TextColumn get recurringTemplateId => text().nullable()();

  /// `synced` | `pending` | `conflict`. Local Drift only.
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending'))();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// Used for sync delta pulls.
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// **Soft delete only. Never hard delete.**
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
