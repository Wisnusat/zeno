import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/firestore/collection_refs.dart';
import '../../../core/models/models.dart';
import '../../../core/enums/goal_status.dart';

/// Access point for saving-goal data (Firestore).
///
/// Adding a contribution bumps `currentAmountIdr` and auto-completes the goal
/// at 100% — run in a Firestore transaction for atomicity (mirrors the old
/// Postgres trigger).
class GoalRepository {
  GoalRepository(this._db);

  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  Col _goals(String userId) => savingGoalsRef(_db, userId);
  Col _contribs(String userId) => goalContributionsRef(_db, userId);

  /// Active goals for the user (`status = active`, not deleted).
  Stream<List<SavingGoalModel>> watchActiveGoals(String userId) {
    return _goals(userId)
        .where('isDeleted', isEqualTo: false)
        .where('status', isEqualTo: GoalStatus.active.name)
        .orderBy('createdAt')
        .snapshots()
        .map((s) => s.docs.map(SavingGoalModel.fromDoc).toList());
  }

  /// All non-deleted goals for the user (any status), newest first.
  Stream<List<SavingGoalModel>> watchAllGoals(String userId) {
    return _goals(userId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(SavingGoalModel.fromDoc).toList());
  }

  /// Watch a single goal by id (null once deleted / missing).
  Stream<SavingGoalModel?> watchGoalById(String userId, String id) {
    return _goals(userId).doc(id).snapshots().map((d) {
      if (!d.exists) return null;
      if ((d.data()?['isDeleted'] as bool?) ?? false) return null;
      return SavingGoalModel.fromDoc(d);
    });
  }

  /// Contributions for a goal, newest first.
  Stream<List<GoalContributionModel>> watchContributions(
    String userId,
    String goalId,
  ) {
    return _contribs(userId)
        .where('goalId', isEqualTo: goalId)
        .orderBy('contributedAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(GoalContributionModel.fromDoc).toList());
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
    final model = SavingGoalModel(
      id: id,
      userId: userId,
      name: name,
      targetAmountIdr: targetAmountIdr,
      currentAmountIdr: 0,
      monthlyTargetIdr: monthlyTargetIdr,
      deadline: deadline,
      status: GoalStatus.active.name,
      emoji: emoji,
      createdAt: now,
      updatedAt: now,
    );
    await _goals(userId).doc(id).set(model.toMap());
    return id;
  }

  /// Update editable fields on a goal.
  Future<void> updateGoal({
    required String userId,
    required String id,
    String? name,
    int? targetAmountIdr,
    int? monthlyTargetIdr,
    DateTime? deadline,
    GoalStatus? status,
  }) {
    return _goals(userId).doc(id).update({
      if (name != null) 'name': name,
      if (targetAmountIdr != null) 'targetAmountIdr': targetAmountIdr,
      if (monthlyTargetIdr != null) 'monthlyTargetIdr': monthlyTargetIdr,
      if (deadline != null) 'deadline': Timestamp.fromDate(deadline),
      if (status != null) 'status': status.name,
      'updatedAt': Timestamp.now(),
    });
  }

  /// Soft-delete a goal (removed from the daily budget reserve immediately).
  Future<void> softDelete(String userId, String id) {
    final now = Timestamp.now();
    return _goals(userId).doc(id).update({
      'isDeleted': true,
      'deletedAt': now,
      'updatedAt': now,
    });
  }

  /// Toggle a goal between active and paused.
  Future<void> setPaused(String userId, String id, bool paused) {
    return updateGoal(
      userId: userId,
      id: id,
      status: paused ? GoalStatus.paused : GoalStatus.active,
    );
  }

  /// Record a contribution and bump the goal's `currentAmountIdr`. Auto-marks
  /// the goal completed once it reaches its target.
  ///
  /// Uses a Firestore transaction — **requires connectivity**. Throws
  /// [FirebaseException] (`code == 'unavailable'`) while offline; callers should
  /// surface a "needs connection" message.
  Future<void> addContribution({
    required String goalId,
    required String userId,
    required int amountIdr,
    DateTime? contributedAt,
    String? note,
  }) async {
    final now = DateTime.now();
    final goalRef = _goals(userId).doc(goalId);
    await _db.runTransaction((txn) async {
      final goalSnap = await txn.get(goalRef);
      final goal = SavingGoalModel.fromDoc(goalSnap);
      final newAmount = (goal.currentAmountIdr + amountIdr)
          .clamp(0, goal.targetAmountIdr)
          .toInt();
      final completed = newAmount >= goal.targetAmountIdr;

      final contribRef = _contribs(userId).doc(_uuid.v4());
      txn.set(contribRef, {
        'userId': userId,
        'goalId': goalId,
        'amountIdr': amountIdr,
        'contributedAt': Timestamp.fromDate(contributedAt ?? now),
        'note': note,
        'createdAt': Timestamp.fromDate(now),
      });
      txn.update(goalRef, {
        'currentAmountIdr': newAmount,
        'status':
            completed ? GoalStatus.completed.name : GoalStatus.active.name,
        'updatedAt': Timestamp.fromDate(now),
      });
    });
  }
}
