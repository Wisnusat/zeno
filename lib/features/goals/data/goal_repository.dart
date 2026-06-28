import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../core/enums/goal_status.dart';

/// Access point for saving-goal data (local Drift).
///
/// Phase 3 needs only the active-goals read (to reserve `monthly_target_idr`
/// from the daily budget). Full CRUD + contributions land in Phase 7.
class GoalRepository {
  GoalRepository(this._db);

  final AppDatabase _db;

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
}
