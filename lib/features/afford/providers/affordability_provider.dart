import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/enums/transaction_type.dart';
import '../../../core/extensions/int_extensions.dart';
import '../../home/providers/balance_summary_provider.dart';
import '../../home/providers/home_data_providers.dart';
import '../../insights/providers/insights_providers.dart';

part 'affordability_provider.g.dart';

enum Verdict { safe, thinkTwice, notNow }

/// One save-up option (how long + how much per month).
class SavePlan {
  const SavePlan({
    required this.months,
    required this.monthlyIdr,
    required this.readyBy,
  });

  final int months;
  final int monthlyIdr;
  final DateTime readyBy;
}

/// The full affordability verdict for a price.
class Affordability {
  const Affordability({
    required this.verdict,
    required this.balanceAfterIdr,
    required this.newDailyBudgetIdr,
    required this.consequence,
    this.needsBalanceSetup = false,
    this.capacityNonPositive = false,
    this.planA,
    this.planB,
    this.confirmLargePrice = false,
  });

  final Verdict verdict;
  final int balanceAfterIdr;
  final int newDailyBudgetIdr;
  final String consequence;

  /// No balance recorded yet — ask the user to add income first.
  final bool needsBalanceSetup;

  /// Spending ≥ earning over the last months — no save-up plan possible.
  final bool capacityNonPositive;

  final SavePlan? planA;
  final SavePlan? planB;

  /// Price is suspiciously large vs balance (likely a mistype).
  final bool confirmLargePrice;

  bool get isSafe => verdict == Verdict.safe;
}

/// Average monthly net (income − expense) over the last 3 months with data,
/// clamped ≥ 0. Drives the save-up plan.
@riverpod
int savingsCapacity(Ref ref) {
  final now = DateTime.now();
  final incomeStr = TransactionType.income.toSupabase();
  final expenseStr = TransactionType.expense.toSupabase();

  var totalNet = 0;
  var monthsWithData = 0;
  for (var i = 0; i < 3; i++) {
    final month = DateTime(now.year, now.month - i);
    final txns =
        ref.watch(monthTransactionsProvider(month)).valueOrNull ?? const [];
    if (txns.isEmpty) continue;
    var income = 0;
    var expense = 0;
    for (final t in txns) {
      if (t.type == incomeStr) {
        income += t.amountIdr;
      } else if (t.type == expenseStr) {
        expense += t.amountIdr;
      }
    }
    totalNet += income - expense;
    monthsWithData++;
  }
  if (monthsWithData == 0) return 0;
  final avg = totalNet / monthsWithData;
  return avg < 0 ? 0 : avg.floor();
}

/// Computes the verdict + save-up plan for a candidate [price].
@riverpod
Affordability affordability(Ref ref, int price) {
  final balanceSummary = ref.watch(balanceSummaryProvider);
  final goals = ref.watch(activeSavingGoalsProvider).valueOrNull ?? const [];
  final capacity = ref.watch(savingsCapacityProvider);

  final balance = balanceSummary.balanceIdr;
  final daysRemaining = balanceSummary.daysRemaining;
  final reserved = goals.fold<int>(0, (s, g) => s + g.monthlyTargetIdr);
  final available = balance - reserved;

  if (balance <= 0) {
    return Affordability(
      verdict: Verdict.notNow,
      balanceAfterIdr: balance - price,
      newDailyBudgetIdr: 0,
      consequence: '',
      needsBalanceSetup: true,
    );
  }

  final balanceAfter = balance - price;
  final newDailyBudget =
      balanceAfter <= 0 ? 0 : balanceAfter ~/ daysRemaining;
  final budgetPctUsed = available > 0 ? price / available * 100 : 1000.0;

  // Worst-case goal delay (days) across active goals.
  var goalDelayDays = 0.0;
  for (final g in goals) {
    if (g.monthlyTargetIdr <= 0) continue;
    final delay = price / (g.monthlyTargetIdr / 30);
    if (delay > goalDelayDays) goalDelayDays = delay;
  }

  final Verdict verdict;
  if (balanceAfter < 0 ||
      budgetPctUsed > 90 ||
      (goals.isNotEmpty && goalDelayDays > 30)) {
    verdict = Verdict.notNow;
  } else if ((balanceAfter / balance) < 0.10 ||
      newDailyBudget < AppConstants.defaultDailyFloor ||
      goalDelayDays > 7) {
    verdict = Verdict.thinkTwice;
  } else {
    verdict = Verdict.safe;
  }

  // Save-up plan (only meaningful when the verdict isn't Safe).
  final capacityNonPositive = capacity <= 0;
  SavePlan? planA;
  SavePlan? planB;
  if (verdict != Verdict.safe && !capacityNonPositive) {
    var months = (price / (capacity * 0.5)).ceil();
    months = months.clamp(2, AppConstants.maxGoalMonths);
    planA = _plan(price, months);
    if (months > 2) planB = _plan(price, months - 1);
  }

  return Affordability(
    verdict: verdict,
    balanceAfterIdr: balanceAfter,
    newDailyBudgetIdr: newDailyBudget,
    capacityNonPositive: verdict != Verdict.safe && capacityNonPositive,
    planA: planA,
    planB: planB,
    confirmLargePrice: price / balance > 50,
    consequence: _consequence(
      verdict: verdict,
      newDailyBudget: newDailyBudget,
      daysRemaining: daysRemaining,
      balance: balance,
      price: price,
      balanceAfter: balanceAfter,
      planA: planA,
    ),
  );
}

SavePlan _plan(int price, int months) {
  return SavePlan(
    months: months,
    monthlyIdr: (price / months).ceil(),
    readyBy: DateTime.now().add(Duration(days: months * 30)),
  );
}

String _consequence({
  required Verdict verdict,
  required int newDailyBudget,
  required int daysRemaining,
  required int balance,
  required int price,
  required int balanceAfter,
  required SavePlan? planA,
}) {
  switch (verdict) {
    case Verdict.safe:
      return 'Still ${newDailyBudget.displayIDR}/day for the next '
          '$daysRemaining days. Your budget stays comfortable.';
    case Verdict.thinkTwice:
      final plan = planA == null
          ? ''
          : ' Consider saving ${planA.monthlyIdr.displayIDR}/month for '
              '${planA.months} months instead.';
      return "You'd be down to ${newDailyBudget.displayIDR}/day — "
          "that's tight.$plan";
    case Verdict.notNow:
      if (balanceAfter < 0) {
        final multiplier = (price / balance).toStringAsFixed(1);
        return 'This is $multiplier× your current balance. Buying now would '
            'put you ${(-balanceAfter).displayIDR} in the negative.';
      }
      return 'This would use almost everything you have spendable this month.';
  }
}
