import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../../settings/providers/user_profile_provider.dart';
import '../../providers/daily_budget_provider.dart';
import '../../providers/today_spend_provider.dart';
import '../widgets/budget_breakdown_row.dart';

/// Dedicated daily safe-to-spend screen. Opened from the home balance card and
/// the safe-to-spend pill. Shows the figure, how it's derived, today's spend,
/// a goal-reserve comparison toggle, and month progress.
class DailyBudgetScreen extends ConsumerStatefulWidget {
  const DailyBudgetScreen({super.key});

  @override
  ConsumerState<DailyBudgetScreen> createState() => _DailyBudgetScreenState();
}

class _DailyBudgetScreenState extends ConsumerState<DailyBudgetScreen> {
  bool _showReserve = true;

  @override
  Widget build(BuildContext context) {
    final info = ref.watch(dailyBudgetProvider);
    final spentToday = ref.watch(todaySpendProvider);

    final withReserve = info.dailyBudgetIdr;
    final withoutReserve = info.daysRemaining > 0
        ? (info.balanceIdr <= 0 ? 0 : info.balanceIdr ~/ info.daysRemaining)
        : 0;
    final hasReserve = info.reservedForGoalsIdr > 0;
    final displayed = _showReserve ? withReserve : withoutReserve;
    final extraPerDay = withoutReserve - withReserve;

    final floor = ref.watch(dailyFloorProvider);
    final state = _stateFor(displayed, floor);
    final remainingToday = (displayed - spentToday).clamp(0, displayed);

    final now = DateTime.now();
    final daysElapsed = now.daysElapsed;
    final daysInMonth = now.daysInMonth;

    return Scaffold(
      appBar: AppBar(title: const Text('Your day')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.huge,
        ),
        children: [
          _HeroCard(
            amount: displayed,
            message: _messageFor(state),
            daysRemaining: info.daysRemaining,
            month: now,
            state: state,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text("HOW IT'S CALCULATED",
              style: AppTextStyles.microCap.copyWith(
                  color: AppColors.inkSecondary, letterSpacing: 0.8)),
          const SizedBox(height: AppSpacing.sm),
          BudgetBreakdownRow(
            label: 'Balance',
            value: info.balanceIdr.displayIDR,
          ),
          if (_showReserve)
            BudgetBreakdownRow(
              label: 'Goal reserve',
              prefix: '−',
              value: info.reservedForGoalsIdr.displayIDR,
            ),
          BudgetBreakdownRow(
            label: 'Days remaining',
            prefix: '÷',
            value: '${info.daysRemaining}',
          ),
          const Divider(color: AppColors.hairline, height: AppSpacing.lg),
          BudgetBreakdownRow(
            label: 'Daily budget',
            prefix: '=',
            value: displayed.displayIDR,
            emphasized: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(color: AppColors.hairline, height: 1),
          const SizedBox(height: AppSpacing.md),
          _TodayRow(label: 'Spent today', value: spentToday.displayIDR),
          _TodayRow(
            label: 'Remaining today',
            value: remainingToday.displayIDR,
            accent: true,
          ),
          if (hasReserve) ...[
            const SizedBox(height: AppSpacing.lg),
            _ReserveToggle(
              showReserve: _showReserve,
              extraPerDay: extraPerDay,
              onToggle: () => setState(() => _showReserve = !_showReserve),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          _MonthProgress(elapsed: daysElapsed, total: daysInMonth),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.amount,
    required this.message,
    required this.daysRemaining,
    required this.month,
    required this.state,
  });

  final int amount;
  final String message;
  final int daysRemaining;
  final DateTime month;
  final DailyBudgetState state;

  @override
  Widget build(BuildContext context) {
    final (bg, accent) = _colorsFor(state);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Text('Safe to spend today',
              style: AppTextStyles.bodyMd.copyWith(color: accent)),
          const SizedBox(height: AppSpacing.sm),
          Text(amount.formatIDR,
              style: AppTextStyles.amountDisplay.copyWith(color: accent)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$daysRemaining ${daysRemaining == 1 ? "day" : "days"} '
            'left in ${month.monthLabelFull}',
            style: AppTextStyles.caption.copyWith(
              color: accent.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(message,
              style: AppTextStyles.bodyMd.copyWith(color: accent)),
        ],
      ),
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Text(label,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute)),
          const Spacer(),
          Text(value,
              style: AppTextStyles.amountMd.copyWith(
                color: accent ? AppColors.primary : AppColors.ink,
              )),
        ],
      ),
    );
  }
}

class _ReserveToggle extends StatelessWidget {
  const _ReserveToggle({
    required this.showReserve,
    required this.extraPerDay,
    required this.onToggle,
  });

  final bool showReserve;
  final int extraPerDay;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.canvasSoft,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Row(
            children: [
              const Icon(Icons.swap_horiz, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  showReserve
                      ? 'Show budget without goal reserve '
                          '(+${extraPerDay.displayIDR}/day)'
                      : 'Showing without goal reserve — tap to include it',
                  style: AppTextStyles.bodyMd
                      .copyWith(color: AppColors.inkSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthProgress extends StatelessWidget {
  const _MonthProgress({required this.elapsed, required this.total});

  final int elapsed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : elapsed / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('MONTH PROGRESS',
                style: AppTextStyles.microCap.copyWith(
                    color: AppColors.inkSecondary, letterSpacing: 0.8)),
            const Spacer(),
            Text('$elapsed/$total days', style: AppTextStyles.caption),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.canvasSoft,
            valueColor:
                const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// State helpers (mirror the daily budget state thresholds)
// ---------------------------------------------------------------------------

DailyBudgetState _stateFor(int budget, int floor) {
  if (budget == 0) return DailyBudgetState.zero;
  if (budget >= AppConstants.comfortableDailyBudget) {
    return DailyBudgetState.comfortable;
  }
  if (budget >= floor) {
    return DailyBudgetState.mindful;
  }
  return DailyBudgetState.tight;
}

String _messageFor(DailyBudgetState state) => switch (state) {
      DailyBudgetState.comfortable => "You're on track today",
      DailyBudgetState.mindful => 'Be thoughtful today',
      DailyBudgetState.tight => 'Essentials only today',
      DailyBudgetState.zero => 'Focus on getting back to zero first',
    };

(Color, Color) _colorsFor(DailyBudgetState state) => switch (state) {
      DailyBudgetState.comfortable =>
        (AppColors.budgetComfortableBg, AppColors.success),
      DailyBudgetState.mindful =>
        (AppColors.budgetMindfulBg, const Color(0xFF8A5A12)),
      DailyBudgetState.tight => (AppColors.budgetTightBg, AppColors.error),
      DailyBudgetState.zero =>
        (AppColors.balanceCriticalBg, AppColors.balanceNegativeText),
    };
