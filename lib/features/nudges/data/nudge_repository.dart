import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/enums/nudge_type.dart';

/// Access point for nudge logging + frequency-cap checks (local Drift).
class NudgeRepository {
  NudgeRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Undismissed in-app nudges from the last 30 days, newest first. Drives the
  /// home banner.
  Stream<List<NudgeLogTableData>> watchActive(String userId) {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return (_db.select(_db.nudgeLogTable)
          ..where((n) =>
              n.userId.equals(userId) &
              n.dismissedAt.isNull() &
              n.sentAt.isBiggerThanValue(cutoff))
          ..orderBy([
            (n) => OrderingTerm(expression: n.sentAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Log a nudge (in-app delivery).
  Future<void> log({
    required String userId,
    required NudgeType type,
    String? payload,
  }) {
    return _db.into(_db.nudgeLogTable).insert(
          NudgeLogTableCompanion.insert(
            id: _uuid.v4(),
            userId: userId,
            nudgeType: type.name,
            payload: Value(payload),
            deliveredVia: const Value('in_app'),
            sentAt: Value(DateTime.now()),
          ),
        );
  }

  /// Mark a nudge dismissed (won't re-show).
  Future<void> dismiss(String id) {
    return (_db.update(_db.nudgeLogTable)..where((n) => n.id.equals(id)))
        .write(NudgeLogTableCompanion(dismissedAt: Value(DateTime.now())));
  }

  /// Most recent nudge time for the user (any type).
  Future<DateTime?> lastSentAt(String userId) async {
    final row = await (_db.select(_db.nudgeLogTable)
          ..where((n) => n.userId.equals(userId))
          ..orderBy([
            (n) => OrderingTerm(expression: n.sentAt, mode: OrderingMode.desc),
          ])
          ..limit(1))
        .getSingleOrNull();
    return row?.sentAt;
  }

  /// Count of nudges sent in the last 7 days.
  Future<int> weeklyCount(String userId) async {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final rows = await (_db.select(_db.nudgeLogTable)
          ..where((n) =>
              n.userId.equals(userId) & n.sentAt.isBiggerThanValue(cutoff)))
        .get();
    return rows.length;
  }

  /// Whether a [type] nudge was already sent since [since] (used for the
  /// per-day / per-month caps). [categoryId] narrows the payload match.
  Future<bool> sentSince({
    required String userId,
    required NudgeType type,
    required DateTime since,
    String? categoryId,
  }) async {
    final rows = await (_db.select(_db.nudgeLogTable)
          ..where((n) =>
              n.userId.equals(userId) &
              n.nudgeType.equals(type.name) &
              n.sentAt.isBiggerThanValue(since)))
        .get();
    if (categoryId == null) return rows.isNotEmpty;
    return rows.any((r) => (r.payload ?? '').contains(categoryId));
  }
}
