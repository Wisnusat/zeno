import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/firestore/collection_refs.dart';
import '../../../core/models/models.dart';

/// Single access point for transaction data (Firestore, offline-first via the
/// SDK's local cache).
///
/// All reads filter `isDeleted == false`. Writes are optimistic — the SDK
/// queues them while offline and syncs on reconnect.
class TransactionRepository {
  TransactionRepository(this._db);

  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  Col _txns(String userId) => transactionsRef(_db, userId);
  Col _templates(String userId) => recurringTemplatesRef(_db, userId);

  /// All of the user's transactions within [month] (income + expense),
  /// newest first.
  Stream<List<TransactionModel>> watchMonth(String userId, DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    return _txns(userId)
        .where('isDeleted', isEqualTo: false)
        .where('transactionDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('transactionDate', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('transactionDate', descending: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(TransactionModel.fromDoc).toList());
  }

  /// The user's most recent transactions across all dates.
  Stream<List<TransactionModel>> watchRecent(String userId, {int limit = 5}) {
    return _txns(userId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('transactionDate', descending: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs.map(TransactionModel.fromDoc).toList());
  }

  /// The earliest transaction date for the user. Null when there are none.
  Future<DateTime?> earliestTransactionDate(String userId) async {
    final snap = await _txns(userId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('transactionDate')
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return TransactionModel.fromDoc(snap.docs.first).transactionDate;
  }

  /// Insert a new transaction.
  Future<void> insert(TransactionModel txn) {
    return _txns(txn.userId).doc(txn.id).set(txn.toMap());
  }

  /// Whether a same amount + category + type already exists within a day of
  /// [date]. Queries by category + date range, then filters in memory to avoid
  /// a wide composite index.
  Future<bool> hasPotentialDuplicate({
    required String userId,
    required int amountIdr,
    required String categoryId,
    required String type,
    required DateTime date,
  }) async {
    final from = date.subtract(const Duration(days: 1));
    final to = date.add(const Duration(days: 1));
    final snap = await _txns(userId)
        .where('categoryId', isEqualTo: categoryId)
        .where('transactionDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('transactionDate', isLessThanOrEqualTo: Timestamp.fromDate(to))
        .get();
    return snap.docs.map(TransactionModel.fromDoc).any(
          (t) => !t.isDeleted && t.amountIdr == amountIdr && t.type == type,
        );
  }

  /// Soft-delete: sets `isDeleted = true` and stamps `deletedAt`.
  Future<void> softDelete(String userId, String id) {
    final now = Timestamp.now();
    return _txns(userId).doc(id).update({
      'isDeleted': true,
      'deletedAt': now,
      'updatedAt': now,
    });
  }

  /// Replace an existing transaction.
  Future<void> update(TransactionModel txn) {
    return _txns(txn.userId).doc(txn.id).set(txn.toMap());
  }

  // --- Recurring templates ------------------------------------------------

  /// Active recurring templates for the user.
  Stream<List<RecurringTemplateModel>> watchActiveTemplates(String userId) {
    return _templates(userId)
        .where('isDeleted', isEqualTo: false)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt')
        .snapshots()
        .map((s) => s.docs.map(RecurringTemplateModel.fromDoc).toList());
  }

  /// Create a recurring template (from a transaction flagged recurring).
  Future<void> insertTemplate({
    required String userId,
    required int amountIdr,
    required String type,
    required String categoryId,
    String? note,
    required int dayOfMonth,
  }) {
    final now = DateTime.now();
    final model = RecurringTemplateModel(
      id: _uuid.v4(),
      userId: userId,
      amountIdr: amountIdr,
      type: type,
      categoryId: categoryId,
      note: note,
      dayOfMonth: dayOfMonth,
      createdAt: now,
      updatedAt: now,
    );
    return _templates(userId).doc(model.id).set(model.toMap());
  }

  /// Batch-insert transactions from [templates] dated [date]. Each row links
  /// back to its template via `recurringTemplateId`.
  Future<void> recordFromTemplates(
    String userId,
    List<RecurringTemplateModel> templates,
    DateTime date,
  ) async {
    if (templates.isEmpty) return;
    final now = DateTime.now();
    final day = DateTime(date.year, date.month, date.day);
    final batch = _db.batch();
    for (final t in templates) {
      final model = TransactionModel(
        id: _uuid.v4(),
        userId: userId,
        amountIdr: t.amountIdr,
        type: t.type,
        categoryId: t.categoryId,
        note: t.note,
        transactionDate: day,
        isRecurring: true,
        recurringTemplateId: t.id,
        createdAt: now,
        updatedAt: now,
      );
      batch.set(_txns(userId).doc(model.id), model.toMap());
    }
    await batch.commit();
  }
}
