import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';

/// Single access point for category data (local Drift).
///
/// System categories (`isSystem = true`, `userId = null`) are seeded once on
/// first launch; user categories are scoped to the signed-in user. All reads
/// filter `deletedAt IS NULL`.
class CategoryRepository {
  CategoryRepository(this._db);

  final AppDatabase _db;

  /// System + the user's own categories, ordered by `sortOrder`.
  Stream<List<CategoriesTableData>> watchAll(String userId) {
    return (_db.select(_db.categoriesTable)
          ..where((c) =>
              c.deletedAt.isNull() &
              (c.isSystem.equals(true) | c.userId.equals(userId)))
          ..orderBy([(c) => OrderingTerm(expression: c.sortOrder)]))
        .watch();
  }

  /// One-shot fetch of all active categories (system + user).
  Future<List<CategoriesTableData>> getAll(String userId) {
    return (_db.select(_db.categoriesTable)
          ..where((c) =>
              c.deletedAt.isNull() &
              (c.isSystem.equals(true) | c.userId.equals(userId)))
          ..orderBy([(c) => OrderingTerm(expression: c.sortOrder)]))
        .get();
  }

  /// Seed the 10 system categories if none exist yet. Idempotent.
  Future<void> ensureSeeded() async {
    final existing = await (_db.select(_db.categoriesTable)
          ..where((c) => c.isSystem.equals(true))
          ..limit(1))
        .get();
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    CategoriesTableCompanion seed(
      String id,
      String name,
      String icon,
      String color,
      int order,
    ) {
      return CategoriesTableCompanion.insert(
        id: id,
        name: name,
        icon: Value(icon),
        colorHex: Value(color),
        sortOrder: Value(order),
        isSystem: const Value(true),
        createdAt: Value(now),
        updatedAt: Value(now),
      );
    }

    await _db.batch((b) {
      b.insertAll(_db.categoriesTable, [
        seed('sys-food', 'Food & drink', '🍔', '#E24B4A', 0),
        seed('sys-transport', 'Transport', '🚗', '#378ADD', 1),
        seed('sys-bills', 'Bills', '🧾', '#7F77DD', 2),
        seed('sys-shopping', 'Shopping', '🛍️', '#D85A30', 3),
        seed('sys-entertainment', 'Entertainment', '🎮', '#EF9F27', 4),
        seed('sys-health', 'Health', '💊', '#3B6D11', 5),
        seed('sys-education', 'Education', '📚', '#185FA5', 6),
        seed('sys-travel', 'Travel', '✈️', '#0F6E56', 7),
        seed('sys-salary', 'Salary', '💰', '#27500A', 8),
        seed('sys-other', 'Other', '📦', '#888780', 9),
      ]);
    });
  }
}
