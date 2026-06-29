import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/enums/transaction_type.dart';
import '../../home/providers/home_data_providers.dart';

part 'today_spend_provider.g.dart';

/// Total expense recorded for *today* (used by the daily budget screen to show
/// "spent today" and "remaining today").
@riverpod
int todaySpend(Ref ref) {
  final txns =
      ref.watch(monthlyTransactionsProvider).valueOrNull ?? const [];
  final now = DateTime.now();
  final expense = TransactionType.expense.toSupabase();

  var total = 0;
  for (final t in txns) {
    if (t.type != expense) continue;
    final d = t.transactionDate;
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      total += t.amountIdr;
    }
  }
  return total;
}
