import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../providers/affordability_provider.dart';

/// The verdict result card — green (Safe), amber (Think twice), or red
/// (Not right now) — with balance-after, new daily budget, and consequence text.
class VerdictCard extends StatelessWidget {
  const VerdictCard({super.key, required this.result});

  final Affordability result;

  @override
  Widget build(BuildContext context) {
    final v = _visualsFor(result.verdict);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: v.bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: v.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(v.icon, size: 18, color: AppColors.onPrimary),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                v.title,
                style: AppTextStyles.headingSm.copyWith(color: v.accent),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _Row(
            label: 'Balance after',
            value: result.balanceAfterIdr.displayIDR,
            valueColor:
                result.balanceAfterIdr < 0 ? AppColors.error : AppColors.ink,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Row(
            label: 'New daily budget',
            value: '${result.newDailyBudgetIdr.displayIDR}/day',
            valueColor: AppColors.ink,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            result.consequence,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkSecondary),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(value, style: AppTextStyles.amountMd.copyWith(color: valueColor)),
      ],
    );
  }
}

class _Visuals {
  const _Visuals(this.title, this.icon, this.bg, this.accent);
  final String title;
  final IconData icon;
  final Color bg;
  final Color accent;
}

_Visuals _visualsFor(Verdict verdict) => switch (verdict) {
  Verdict.safe => const _Visuals(
    'Yes, you can!',
    Icons.check_rounded,
    AppColors.budgetComfortableBg,
    AppColors.success,
  ),
  Verdict.thinkTwice => const _Visuals(
    'Think twice',
    Icons.pause_rounded,
    AppColors.budgetMindfulBg,
    Color(0xFF8A5A12),
  ),
  Verdict.notNow => const _Visuals(
    'Not right now',
    Icons.close_rounded,
    AppColors.budgetTightBg,
    AppColors.error,
  ),
};
