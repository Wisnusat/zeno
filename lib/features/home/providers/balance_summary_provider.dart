import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/enums/transaction_type.dart';
import '../../../core/extensions/int_extensions.dart';
import 'home_data_providers.dart';

part 'balance_summary_provider.g.dart';

/// Visual state of the balance card (see feature spec §2 — Balance card states).
enum BalanceCardState { normal, tight, critical, payday, negative, newUser }

/// Immutable snapshot of the current month's money position.
class BalanceSummary {
  const BalanceSummary({
    required this.balanceIdr,
    required this.incomeIdr,
    required this.spendIdr,
    required this.state,
    required this.month,
    required this.daysRemaining,
    this.message,
  });

  final int balanceIdr;
  final int incomeIdr;
  final int spendIdr;
  final BalanceCardState state;
  final DateTime month;
  final int daysRemaining;

  /// Optional supportive line shown under the balance (null for Normal).
  final String? message;

  bool get isNewUser => state == BalanceCardState.newUser;
}

/// Derives the balance card state + message from this month's transactions.
@riverpod
BalanceSummary balanceSummary(Ref ref) {
  final txns =
      ref.watch(monthlyTransactionsProvider).valueOrNull ?? const [];

  final now = DateTime.now();
  final lastDay = DateTime(now.year, now.month + 1, 0);
  final daysRemaining = (lastDay.day - now.day + 1).clamp(1, 31);

  var income = 0;
  var spend = 0;
  for (final t in txns) {
    if (t.type == TransactionType.income.toSupabase()) {
      income += t.amountIdr;
    } else if (t.type == TransactionType.expense.toSupabase()) {
      spend += t.amountIdr;
    }
  }
  final balance = income - spend;

  final (state, message) = _resolveState(
    income: income,
    spend: spend,
    balance: balance,
  );

  return BalanceSummary(
    balanceIdr: balance,
    incomeIdr: income,
    spendIdr: spend,
    state: state,
    month: DateTime(now.year, now.month),
    daysRemaining: daysRemaining,
    message: message,
  );
}

(BalanceCardState, String?) _resolveState({
  required int income,
  required int spend,
  required int balance,
}) {
  if (income == 0 && spend == 0) {
    return (BalanceCardState.newUser, 'Add your income to get started');
  }
  if (balance < 0) {
    return (
      BalanceCardState.negative,
      "You're in the negative — no spend today",
    );
  }
  // Just got paid, nothing spent yet.
  if (income > 0 && spend == 0) {
    return (BalanceCardState.payday, 'Payday! Your month is fresh.');
  }

  // Ratio of remaining balance to income earned this month.
  final ratio = income > 0 ? balance / income : 1.0;
  if (ratio >= 0.20) {
    return (BalanceCardState.normal, null);
  }
  if (ratio >= 0.10) {
    return (BalanceCardState.tight, "You're cutting it close this month");
  }
  final pctUsed = income > 0 ? ((spend / income) * 100).round() : 100;
  return (
    BalanceCardState.critical,
    "You've used $pctUsed% of your income — ${balance.displayIDR} left",
  );
}

// ---------------------------------------------------------------------------
// Top spending categories
// ---------------------------------------------------------------------------

/// A spending category with its month total and share of total expenses.
class TopCategory {
  const TopCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorHex,
    required this.totalIdr,
    required this.percent,
  });

  final String id;
  final String name;
  final String icon;
  final String colorHex;
  final int totalIdr;

  /// 0.0–1.0 share of total expenses (drives bar width).
  final double percent;
}

/// Top 3 expense categories for the current month, sorted by spend desc.
@riverpod
List<TopCategory> topCategories(Ref ref) {
  final txns =
      ref.watch(monthlyTransactionsProvider).valueOrNull ?? const [];
  final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
  if (txns.isEmpty || cats.isEmpty) return const [];

  final catById = {for (final c in cats) c.id: c};
  final totals = <String, int>{};
  var totalExpense = 0;
  for (final t in txns) {
    if (t.type != TransactionType.expense.toSupabase()) continue;
    totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amountIdr;
    totalExpense += t.amountIdr;
  }
  if (totalExpense == 0) return const [];

  final sorted = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return [
    for (final e in sorted.take(3))
      if (catById[e.key] case final CategoriesTableData c)
        TopCategory(
          id: c.id,
          name: c.name,
          icon: c.icon,
          colorHex: c.colorHex,
          totalIdr: e.value,
          percent: e.value / totalExpense,
        ),
  ];
}
