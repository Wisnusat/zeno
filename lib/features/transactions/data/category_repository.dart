import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';

/// Single access point for category data (local Drift).
///
/// System categories (`isSystem = true`, `userId = null`) are pulled from
/// Supabase by [SyncService]; user categories are scoped to the signed-in user.
/// All reads filter `deletedAt IS NULL`.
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
}
