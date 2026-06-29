import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/enums/goal_status.dart';

/// Access point for saving-goal data (local Drift, offline-first).
///
/// Locally we replicate the server trigger behaviour: inserting a contribution
/// bumps `current_amount_idr` and auto-completes the goal at 100%.
class GoalRepository {
  GoalRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Active goals for the user (`status = active`, not deleted).
  Stream<List<SavingGoalsTableData>> watchActiveGoals(String userId) {
    return (_db.select(_db.savingGoalsTable)
          ..where((g) =>
              g.userId.equals(userId) &
              g.deletedAt.isNull() &
              g.status.equals(GoalStatus.active.name))
          ..orderBy([(g) => OrderingTerm(expression: g.createdAt)]))
        .watch();
  }

  /// All non-deleted goals for the user (any status), newest first.
  Stream<List<SavingGoalsTableData>> watchAllGoals(String userId) {
    return (_db.select(_db.savingGoalsTable)
          ..where((g) => g.userId.equals(userId) & g.deletedAt.isNull())
          ..orderBy([
            (g) =>
                OrderingTerm(expression: g.createdAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Watch a single goal by id (null once deleted / missing).
  Stream<SavingGoalsTableData?> watchGoalById(String id) {
    return (_db.select(_db.savingGoalsTable)
          ..where((g) => g.id.equals(id) & g.deletedAt.isNull())
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Contributions for a goal, newest first.
  Stream<List<GoalContributionsTableData>> watchContributions(String goalId) {
    return (_db.select(_db.goalContributionsTable)
          ..where((c) => c.goalId.equals(goalId))
          ..orderBy([
            (c) => OrderingTerm(
                expression: c.contributedAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Create a new goal. Returns the new id.
  Future<String> insertGoal({
    required String userId,
    required String name,
    required int targetAmountIdr,
    required int monthlyTargetIdr,
    DateTime? deadline,
    String emoji = '🎯',
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.savingGoalsTable).insert(
          SavingGoalsTableCompanion.insert(
            id: id,
            userId: userId,
            name: name,
            targetAmountIdr: targetAmountIdr,
            monthlyTargetIdr: monthlyTargetIdr,
            deadline: Value(deadline),
            emoji: Value(emoji),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return id;
  }

  /// Update editable fields on a goal.
  Future<void> updateGoal({
    required String id,
    String? name,
    int? targetAmountIdr,
    int? monthlyTargetIdr,
    DateTime? deadline,
    GoalStatus? status,
  }) {
    return (_db.update(_db.savingGoalsTable)..where((g) => g.id.equals(id)))
        .write(
      SavingGoalsTableCompanion(
        name: name == null ? const Value.absent() : Value(name),
        targetAmountIdr: targetAmountIdr == null
            ? const Value.absent()
            : Value(targetAmountIdr),
        monthlyTargetIdr: monthlyTargetIdr == null
            ? const Value.absent()
            : Value(monthlyTargetIdr),
        deadline: deadline == null ? const Value.absent() : Value(deadline),
        status: status == null ? const Value.absent() : Value(status.name),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Soft-delete a goal (removed from the daily budget reserve immediately).
  Future<void> softDelete(String id) {
    return (_db.update(_db.savingGoalsTable)..where((g) => g.id.equals(id)))
        .write(
      SavingGoalsTableCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Toggle a goal between active and paused.
  Future<void> setPaused(String id, bool paused) {
    return updateGoal(
      id: id,
      status: paused ? GoalStatus.paused : GoalStatus.active,
    );
  }

  /// Record a contribution and bump the goal's `current_amount_idr`. Auto-marks
  /// the goal completed once it reaches its target (mirrors the server trigger).
  Future<void> addContribution({
    required String goalId,
    required String userId,
    required int amountIdr,
    DateTime? contributedAt,
    String? note,
  }) async {
    final now = DateTime.now();
    await _db.transaction(() async {
      await _db.into(_db.goalContributionsTable).insert(
            GoalContributionsTableCompanion.insert(
              id: _uuid.v4(),
              goalId: goalId,
              userId: userId,
              amountIdr: amountIdr,
              contributedAt: Value(contributedAt ?? now),
              note: Value(note),
              createdAt: Value(now),
            ),
          );

      final goal = await (_db.select(_db.savingGoalsTable)
            ..where((g) => g.id.equals(goalId)))
          .getSingle();
      final newAmount = (goal.currentAmountIdr + amountIdr)
          .clamp(0, goal.targetAmountIdr)
          .toInt();
      final completed = newAmount >= goal.targetAmountIdr;

      await (_db.update(_db.savingGoalsTable)
            ..where((g) => g.id.equals(goalId)))
          .write(
        SavingGoalsTableCompanion(
          currentAmountIdr: Value(newAmount),
          status: Value(
            completed ? GoalStatus.completed.name : GoalStatus.active.name,
          ),
          updatedAt: Value(now),
        ),
      );
    });
  }
}
