import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/app_constants.dart';
import '../../home/providers/balance_summary_provider.dart';
import '../../home/providers/home_data_providers.dart';
import '../../settings/providers/user_profile_provider.dart';

part 'daily_budget_provider.g.dart';

/// Visual state of the daily safe-to-spend amount (feature spec §7).
enum DailyBudgetState { comfortable, mindful, tight, zero }

/// Computed daily safe-to-spend figure and its visual state.
class DailyBudgetInfo {
  const DailyBudgetInfo({
    required this.dailyBudgetIdr,
    required this.balanceIdr,
    required this.reservedForGoalsIdr,
    required this.daysRemaining,
    required this.state,
    required this.message,
  });

  final int dailyBudgetIdr;
  final int balanceIdr;
  final int reservedForGoalsIdr;
  final int daysRemaining;
  final DailyBudgetState state;
  final String message;
}

/// `dailyBudget = (balance - reservedForGoals) / daysRemaining`, clamped ≥ 0.
///
/// Reads the active saving goals for the goal reserve and the balance summary
/// for the current balance + days remaining. Floor is the user's configurable
/// daily floor (default Rp 50.000).
@riverpod
DailyBudgetInfo dailyBudget(Ref ref) {
  final balance = ref.watch(balanceSummaryProvider);
  final goals = ref.watch(activeSavingGoalsProvider).valueOrNull ?? const [];

  final reserved =
      goals.fold<int>(0, (sum, g) => sum + g.monthlyTargetIdr);
  final daysRemaining = balance.daysRemaining;

  final raw = (balance.balanceIdr - reserved) ~/ daysRemaining;
  final dailyBudget = raw < 0 ? 0 : raw;

  final floor = ref.watch(dailyFloorProvider);
  const comfortable = AppConstants.comfortableDailyBudget;

  final (state, message) = switch (dailyBudget) {
    0 => (DailyBudgetState.zero, 'Focus on getting back to zero first'),
    _ when dailyBudget >= comfortable =>
      (DailyBudgetState.comfortable, "You're on track today"),
    _ when dailyBudget >= floor =>
      (DailyBudgetState.mindful, 'Be thoughtful today'),
    _ => (DailyBudgetState.tight, 'Essentials only today'),
  };

  return DailyBudgetInfo(
    dailyBudgetIdr: dailyBudget,
    balanceIdr: balance.balanceIdr,
    reservedForGoalsIdr: reserved,
    daysRemaining: daysRemaining,
    state: state,
    message: message,
  );
}
