import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/enums/goal_status.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../providers/goal_providers.dart';

/// A saving goal summary card: emoji, name, status, progress bar, and the
/// current / target amounts with months remaining.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.goal, this.onTap});

  final SavingGoalsTableData goal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final progress = goalProgressOf(goal);
    final pct = (progress.pct * 100).round();
    final status = _statusOf(goal.status);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(goal.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      goal.name,
                      style: AppTextStyles.bodyLg,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Stack(
                  children: [
                    Container(height: 8, color: AppColors.canvasSoft),
                    LayoutBuilder(
                      builder: (context, constraints) =>
                          TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress.pct),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Container(
                          height: 8,
                          width: constraints.maxWidth * value,
                          decoration: BoxDecoration(
                            color: status == GoalStatus.completed
                                ? AppColors.success
                                : AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Text(
                    '${goal.currentAmountIdr.displayIDR} of '
                    '${goal.targetAmountIdr.displayIDR}',
                    style: AppTextStyles.caption,
                  ),
                  const Spacer(),
                  Text(
                    status == GoalStatus.completed
                        ? '$pct% · done'
                        : '$pct% · ${progress.monthsRemaining} mo left',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final GoalStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = switch (status) {
      GoalStatus.active => ('Active', AppColors.primaryDeep, AppColors.primarySubdued),
      GoalStatus.paused => ('Paused', AppColors.inkMute, AppColors.canvasSoft),
      GoalStatus.completed =>
        ('Done', AppColors.success, AppColors.budgetComfortableBg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.microCap.copyWith(color: color, letterSpacing: 0.6),
      ),
    );
  }
}

GoalStatus _statusOf(String raw) => GoalStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => GoalStatus.active,
    );
