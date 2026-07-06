import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/enums/sync_status.dart';

/// Single access point for transaction data (local Drift, offline-first).
///
/// All reads filter `deletedAt IS NULL`. Writes default to
/// `sync_status = pending` so the (future) SyncQueue can flush them.
class TransactionRepository {
  TransactionRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// All of the user's transactions within [month] (income + expense),
  /// newest first. Aggregates (balance, by-type, top categories) are derived
  /// from this single stream to avoid extra queries.
  Stream<List<TransactionsTableData>> watchMonth(String userId, DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    return (_db.select(_db.transactionsTable)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.transactionDate.isBetweenValues(start, end))
          ..orderBy([
            (t) => OrderingTerm(
                expression: t.transactionDate, mode: OrderingMode.desc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// The user's most recent transactions across all dates.
  Stream<List<TransactionsTableData>> watchRecent(
    String userId, {
    int limit = 5,
  }) {
    return (_db.select(_db.transactionsTable)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm(
                expression: t.transactionDate, mode: OrderingMode.desc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .watch();
  }

  /// The earliest transaction date for the user (used to bound the month
  /// selector). Null when there are no transactions yet.
  Future<DateTime?> earliestTransactionDate(String userId) async {
    final query = _db.select(_db.transactionsTable)
      ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.transactionDate)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row?.transactionDate;
  }

  /// Insert a new transaction (defaults to `sync_status = pending`).
  Future<void> insert(TransactionsTableCompanion txn) {
    return _db.into(_db.transactionsTable).insert(txn);
  }

  /// Whether a same amount + category + type already exists within
  /// [AppConstants.duplicateWindowDays] of [date] (feature spec edge case).
  Future<bool> hasPotentialDuplicate({
    required String userId,
    required int amountIdr,
    required String categoryId,
    required String type,
    required DateTime date,
  }) async {
    final from = date.subtract(const Duration(days: 1));
    final to = date.add(const Duration(days: 1));
    final match = await (_db.select(_db.transactionsTable)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.amountIdr.equals(amountIdr) &
              t.categoryId.equals(categoryId) &
              t.type.equals(type) &
              t.transactionDate.isBetweenValues(from, to))
          ..limit(1))
        .get();
    return match.isNotEmpty;
  }

  /// Soft-delete: sets `deleted_at = now()` and marks the row pending re-sync.
  Future<void> softDelete(String id) {
    return (_db.update(_db.transactionsTable)..where((t) => t.id.equals(id)))
        .write(
      TransactionsTableCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.pending.name),
      ),
    );
  }

  /// Update an existing transaction.
  Future<void> update(TransactionsTableCompanion txn) {
    return _db.update(_db.transactionsTable).replace(txn);
  }

  // --- Recurring templates ------------------------------------------------

  /// Active recurring templates for the user.
  Stream<List<RecurringTemplatesTableData>> watchActiveTemplates(
    String userId,
  ) {
    return (_db.select(_db.recurringTemplatesTable)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .watch();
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
    return _db.into(_db.recurringTemplatesTable).insert(
          RecurringTemplatesTableCompanion.insert(
            id: _uuid.v4(),
            userId: userId,
            amountIdr: amountIdr,
            type: type,
            categoryId: categoryId,
            note: Value(note),
            dayOfMonth: dayOfMonth,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  /// Batch-insert transactions from [templates] dated [date]. Each row links
  /// back to its template via `recurring_template_id`.
  Future<void> recordFromTemplates(
    List<RecurringTemplatesTableData> templates,
    DateTime date,
  ) async {
    if (templates.isEmpty) return;
    final now = DateTime.now();
    await _db.batch((b) {
      for (final t in templates) {
        b.insert(
          _db.transactionsTable,
          TransactionsTableCompanion.insert(
            id: _uuid.v4(),
            userId: t.userId,
            amountIdr: t.amountIdr,
            type: t.type,
            categoryId: t.categoryId,
            note: Value(t.note),
            transactionDate: DateTime(date.year, date.month, date.day),
            isRecurring: const Value(true),
            recurringTemplateId: Value(t.id),
            syncStatus: Value(SyncStatus.pending.name),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
      }
    });
  }
}
