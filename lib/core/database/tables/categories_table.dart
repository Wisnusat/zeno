import 'package:drift/drift.dart';

/// Categories table — system defaults + user-created custom categories.
///
/// System categories have `user_id = NULL` and `is_system = true`.
/// See: documentation/zeno_database_erd.md → categories
class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();

  /// FK → auth.users. NULL for system categories.
  TextColumn get userId => text().nullable()();

  /// 1–50 characters.
  TextColumn get name => text().withLength(min: 1, max: 50)();

  /// Emoji or icon key string.
  TextColumn get icon => text().withDefault(const Constant('📦'))();

  /// Hex color string matching `^#[0-9A-Fa-f]{6}$`.
  TextColumn get colorHex =>
      text().withDefault(const Constant('#888780'))();

  /// Optional per-category budget. Drives overspend nudge.
  IntColumn get monthlyBudgetIdr => integer().nullable()();

  /// User-controlled display order.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// System categories cannot be edited by users.
  BoolColumn get isSystem =>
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
