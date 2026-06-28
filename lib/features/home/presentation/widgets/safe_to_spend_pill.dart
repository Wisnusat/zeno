import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../../daily_budget/providers/daily_budget_provider.dart';

/// "Safe today · Rp 283k →" — the daily safe-to-spend figure. Tapping opens the
/// daily budget screen. Background reflects the budget state.
class SafeToSpendPill extends StatelessWidget {
  const SafeToSpendPill({super.key, required this.info, this.onTap});

  final DailyBudgetInfo info;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colorsFor(info.state);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Safe to spend today',
                    style: AppTextStyles.caption.copyWith(color: fg),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    info.message,
                    style: AppTextStyles.caption.copyWith(
                      color: fg.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                info.dailyBudgetIdr.displayIDR,
                style: AppTextStyles.amountMd.copyWith(color: fg),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.arrow_forward, size: 16, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

(Color, Color) _colorsFor(DailyBudgetState state) {
  switch (state) {
    case DailyBudgetState.comfortable:
      return (AppColors.budgetComfortableBg, AppColors.success);
    case DailyBudgetState.mindful:
      return (AppColors.budgetMindfulBg, const Color(0xFF8A5A12));
    case DailyBudgetState.tight:
      return (AppColors.budgetTightBg, AppColors.error);
    case DailyBudgetState.zero:
      return (AppColors.balanceCriticalBg, AppColors.balanceNegativeText);
  }
}
