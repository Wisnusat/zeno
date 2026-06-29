import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/enums/transaction_type.dart';
import '../../home/providers/home_data_providers.dart';

part 'insights_providers.g.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

/// Income / expense / net totals for a month.
class MonthSummary {
  const MonthSummary({
    required this.incomeIdr,
    required this.expenseIdr,
  });

  final int incomeIdr;
  final int expenseIdr;
  int get netIdr => incomeIdr - expenseIdr;
}

/// A single category's spend for the month with its month-over-month delta.
class CategoryBreakdownItem {
  const CategoryBreakdownItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorHex,
    required this.totalIdr,
    required this.percent,
    required this.deltaPct,
    required this.hasPrior,
  });

  final String id;
  final String name;
  final String icon;
  final String colorHex;
  final int totalIdr;

  /// 0.0–1.0 share of total expense (bar width).
  final double percent;

  /// Month-over-month change vs the same category last month (e.g. 0.18 = +18%).
  /// Null when there is no comparable prior-month spend.
  final double? deltaPct;

  /// Whether the category had any spend last month (drives `—` vs no delta).
  final bool hasPrior;
}

/// Everything the insights screen needs for a given month.
class InsightsData {
  const InsightsData({
    required this.summary,
    required this.breakdown,
  });

  final MonthSummary summary;

  /// Expense categories sorted by spend descending.
  final List<CategoryBreakdownItem> breakdown;

  CategoryBreakdownItem? get biggest =>
      breakdown.isEmpty ? null : breakdown.first;
}

// ---------------------------------------------------------------------------
// Streams
// ---------------------------------------------------------------------------

/// Transactions for an arbitrary [month] (family version of the home stream).
@riverpod
Stream<List<TransactionsTableData>> monthTransactions(
  Ref ref,
  DateTime month,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(transactionRepositoryProvider).watchMonth(userId, month);
}

/// The user's first transaction month (lower bound for the month selector).
@riverpod
Future<DateTime?> firstTransactionMonth(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  // Re-evaluate when new transactions arrive.
  ref.watch(monthTransactionsProvider(_thisMonth()));
  final date =
      await ref.watch(transactionRepositoryProvider).earliestTransactionDate(userId);
  return date == null ? null : DateTime(date.year, date.month);
}

// ---------------------------------------------------------------------------
// Derived insights
// ---------------------------------------------------------------------------

/// Category breakdown + summary for [month], including month-over-month deltas.
@riverpod
InsightsData categoryBreakdown(Ref ref, DateTime month) {
  final thisMonth =
      ref.watch(monthTransactionsProvider(month)).valueOrNull ?? const [];
  final prev = DateTime(month.year, month.month - 1);
  final lastMonth =
      ref.watch(monthTransactionsProvider(prev)).valueOrNull ?? const [];
  final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
  final catById = {for (final c in cats) c.id: c};

  final expenseStr = TransactionType.expense.toSupabase();
  final incomeStr = TransactionType.income.toSupabase();

  var income = 0;
  var expense = 0;
  final totals = <String, int>{};
  for (final t in thisMonth) {
    if (t.type == incomeStr) {
      income += t.amountIdr;
    } else if (t.type == expenseStr) {
      expense += t.amountIdr;
      totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amountIdr;
    }
  }

  final lastTotals = <String, int>{};
  for (final t in lastMonth) {
    if (t.type == expenseStr) {
      lastTotals[t.categoryId] = (lastTotals[t.categoryId] ?? 0) + t.amountIdr;
    }
  }

  final sorted = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final breakdown = <CategoryBreakdownItem>[
    for (final e in sorted)
      if (catById[e.key] case final CategoriesTableData c)
        CategoryBreakdownItem(
          id: c.id,
          name: c.name,
          icon: c.icon,
          colorHex: c.colorHex,
          totalIdr: e.value,
          percent: expense == 0 ? 0 : e.value / expense,
          hasPrior: (lastTotals[e.key] ?? 0) > 0,
          deltaPct: (lastTotals[e.key] ?? 0) > 0
              ? (e.value - lastTotals[e.key]!) / lastTotals[e.key]!
              : null,
        ),
  ];

  return InsightsData(
    summary: MonthSummary(incomeIdr: income, expenseIdr: expense),
    breakdown: breakdown,
  );
}

/// All transactions in [categoryId] for [month], newest first (drill-down).
@riverpod
List<TransactionsTableData> transactionsByCategory(
  Ref ref,
  DateTime month,
  String categoryId,
) {
  final txns =
      ref.watch(monthTransactionsProvider(month)).valueOrNull ?? const [];
  return txns.where((t) => t.categoryId == categoryId).toList();
}

DateTime _thisMonth() {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
}
