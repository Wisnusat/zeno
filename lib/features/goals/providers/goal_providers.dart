import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/models/models.dart';
import '../../home/providers/home_data_providers.dart';

part 'goal_providers.g.dart';

/// All of the user's goals (any status), newest first.
@riverpod
Stream<List<SavingGoalModel>> allGoals(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(goalRepositoryProvider).watchAllGoals(userId);
}

/// A single goal by id.
@riverpod
Stream<SavingGoalModel?> goalById(Ref ref, String id) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);
  return ref.watch(goalRepositoryProvider).watchGoalById(userId, id);
}

/// Contributions for a goal, newest first.
@riverpod
Stream<List<GoalContributionModel>> goalContributions(
  Ref ref,
  String goalId,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(goalRepositoryProvider).watchContributions(userId, goalId);
}

/// Progress figures derived from a goal row.
class GoalProgress {
  const GoalProgress({
    required this.pct,
    required this.remainingIdr,
    required this.monthsRemaining,
  });

  /// 0.0–1.0 (capped).
  final double pct;
  final int remainingIdr;
  final int monthsRemaining;
}

/// Compute progress for a goal row (pct, remaining, months to go).
GoalProgress goalProgressOf(SavingGoalModel g) {
  final pct = g.targetAmountIdr <= 0
      ? 0.0
      : (g.currentAmountIdr / g.targetAmountIdr).clamp(0.0, 1.0);
  final remaining = (g.targetAmountIdr - g.currentAmountIdr).clamp(0, 1 << 62);
  final months = g.monthlyTargetIdr <= 0
      ? 0
      : (remaining / g.monthlyTargetIdr).ceil();
  return GoalProgress(
    pct: pct,
    remainingIdr: remaining,
    monthsRemaining: months,
  );
}
