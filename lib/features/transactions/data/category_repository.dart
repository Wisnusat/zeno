import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/collection_refs.dart';
import '../../../core/models/models.dart';

/// Single access point for category data (Firestore).
///
/// System categories (`isSystem = true`) are seeded once per account into
/// `users/{uid}/categories`; user categories live there too. All reads filter
/// `isDeleted == false`.
class CategoryRepository {
  CategoryRepository(this._db);

  final FirebaseFirestore _db;

  Query<Map<String, dynamic>> _active(String userId) => categoriesRef(_db, userId)
      .where('isDeleted', isEqualTo: false)
      .orderBy('sortOrder');

  /// System + the user's own categories, ordered by `sortOrder`.
  Stream<List<CategoryModel>> watchAll(String userId) {
    return _active(userId)
        .snapshots()
        .map((s) => s.docs.map(CategoryModel.fromDoc).toList());
  }

  /// One-shot fetch of all active categories.
  Future<List<CategoryModel>> getAll(String userId) async {
    final snap = await _active(userId).get();
    return snap.docs.map(CategoryModel.fromDoc).toList();
  }
}
