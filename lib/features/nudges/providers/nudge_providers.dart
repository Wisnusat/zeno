import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/enums/nudge_type.dart';
import '../../../core/enums/transaction_type.dart';
import '../../../core/extensions/int_extensions.dart';
import '../../daily_budget/providers/daily_budget_provider.dart';
import '../../home/providers/balance_summary_provider.dart';
import '../../home/providers/home_data_providers.dart';
import '../../settings/providers/user_profile_provider.dart';
import '../data/nudge_repository.dart';

part 'nudge_providers.g.dart';

@riverpod
NudgeRepository nudgeRepository(Ref ref) =>
    NudgeRepository(ref.watch(appDatabaseProvider));

/// Undismissed in-app nudges (newest first). Drives the home banner.
@riverpod
Stream<List<NudgeLogTableData>> pendingNudges(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(nudgeRepositoryProvider).watchActive(userId);
}

/// The highest-priority undismissed nudge to show, or null.
@riverpod
NudgeLogTableData? topNudge(Ref ref) {
  final nudges = ref.watch(pendingNudgesProvider).valueOrNull ?? const [];
  if (nudges.isEmpty) return null;
  final sorted = [...nudges]..sort((a, b) {
      final pa = _priorityOf(a.nudgeType);
      final pb = _priorityOf(b.nudgeType);
      return pa.compareTo(pb);
    });
  return sorted.first;
}

int _priorityOf(String typeName) {
  final type = NudgeType.values.firstWhere(
    (t) => t.name == typeName,
    orElse: () => NudgeType.reengagement,
  );
  return type.priority;
}

/// Decodes the stored payload message for display.
String nudgeMessage(NudgeLogTableData nudge) {
  try {
    final map = jsonDecode(nudge.payload ?? '{}') as Map<String, dynamic>;
    return (map['message'] as String?) ?? '';
  } catch (_) {
    return '';
  }
}

/// Evaluates nudge triggers on every transaction save and logs at most one
/// (highest priority) in-app nudge, respecting frequency caps.
@riverpod
class NudgeEngine extends _$NudgeEngine {
  @override
  bool build() => false;

  Future<void> evaluateOnSave(int savedAmountIdr) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(nudgeRepositoryProvider);
    final now = DateTime.now();

    final balance = ref.read(balanceSummaryProvider);
    final budget = ref.read(dailyBudgetProvider);
    final floor = ref.read(dailyFloorProvider);
    final txns =
        ref.read(monthlyTransactionsProvider).valueOrNull ?? const [];
    final cats = ref.read(categoriesProvider).valueOrNull ?? const [];

    // Build the highest-priority candidate that's true.
    final candidate = _firstCandidate(
      balance: balance,
      budget: budget,
      floor: floor,
      savedAmountIdr: savedAmountIdr,
      txns: txns,
      cats: cats,
      now: now,
    );
    if (candidate == null) return;

    // Frequency caps. Negative balance bypasses all caps + time window.
    final isNegative = candidate.type == NudgeType.negativeBalance;
    if (!isNegative) {
      if (now.hour < 8 || now.hour >= 22) return; // 8am–10pm window
      final last = await repo.lastSentAt(userId);
      if (last != null && now.difference(last) < const Duration(hours: 24)) {
        return;
      }
      if (await repo.weeklyCount(userId) >= 3) return;
    }

    // Per-type recurrence caps.
    final perType = switch (candidate.type) {
      NudgeType.categoryOverspend => await repo.sentSince(
          userId: userId,
          type: candidate.type,
          since: DateTime(now.year, now.month),
          categoryId: candidate.categoryId,
        ),
      _ => await repo.sentSince(
          userId: userId,
          type: candidate.type,
          since: DateTime(now.year, now.month, now.day),
        ),
    };
    if (perType) return; // already sent within the cap window

    await repo.log(
      userId: userId,
      type: candidate.type,
      payload: jsonEncode({
        'message': candidate.message,
        if (candidate.categoryId != null) 'category_id': candidate.categoryId,
      }),
    );
  }

  _NudgeCandidate? _firstCandidate({
    required BalanceSummary balance,
    required DailyBudgetInfo budget,
    required int floor,
    required int savedAmountIdr,
    required List<TransactionsTableData> txns,
    required List<CategoriesTableData> cats,
    required DateTime now,
  }) {
    // 1 — Negative balance.
    if (balance.balanceIdr < 0) {
      return _NudgeCandidate(
        NudgeType.negativeBalance,
        "You're in the negative. Focus on getting back to zero — "
        'no spend today.',
      );
    }

    // 2 — Daily budget below the user's floor.
    if (budget.dailyBudgetIdr < floor) {
      return _NudgeCandidate(
        NudgeType.dailyBudgetLow,
        "You're down to ${budget.dailyBudgetIdr.displayIDR}/day for the rest "
        'of the month. Essentials only.',
      );
    }

    // 3 — Category overspend (≥ 80% of its monthly budget).
    final expenseStr = TransactionType.expense.toSupabase();
    final spendByCat = <String, int>{};
    for (final t in txns) {
      if (t.type == expenseStr) {
        spendByCat[t.categoryId] = (spendByCat[t.categoryId] ?? 0) + t.amountIdr;
      }
    }
    for (final c in cats) {
      final cap = c.monthlyBudgetIdr;
      if (cap == null || cap <= 0) continue;
      final spent = spendByCat[c.id] ?? 0;
      final pct = spent / cap * 100;
      if (pct >= 80) {
        final remaining = (cap - spent).clamp(0, cap);
        return _NudgeCandidate(
          NudgeType.categoryOverspend,
          "You've used ${pct.round()}% of your ${c.name} budget — "
          '${remaining.displayIDR} left.',
          categoryId: c.id,
        );
      }
    }

    // 4 — Unusual spike (this save > 3× average daily spend).
    final daysElapsed = now.day;
    final avgDaily = daysElapsed > 0 ? balance.spendIdr / daysElapsed : 0;
    if (avgDaily > 0 && savedAmountIdr > avgDaily * 3) {
      return _NudgeCandidate(
        NudgeType.unusualSpike,
        'That ${savedAmountIdr.displayIDR} spend is bigger than your usual '
        'daily budget. Everything okay?',
      );
    }

    return null;
  }
}

class _NudgeCandidate {
  _NudgeCandidate(this.type, this.message, {this.categoryId});
  final NudgeType type;
  final String message;
  final String? categoryId;
}
