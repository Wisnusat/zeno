import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../providers/affordability_provider.dart';

/// Shows up to two selectable save-up options (comfortable / faster). The
/// chosen plan feeds the page-level "Start saving goal" CTA. No button here —
/// the action lives at the bottom of the screen to avoid competing CTAs.
class SaveUpPlanCard extends StatelessWidget {
  const SaveUpPlanCard({
    super.key,
    required this.result,
    required this.selectedIndex,
    required this.onSelect,
    this.onStartGoal,
  });

  final Affordability result;

  /// 0 = comfortable (planA), 1 = faster (planB).
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Tapped via the "Start Saving" text action in the header.
  final VoidCallback? onStartGoal;

  @override
  Widget build(BuildContext context) {
    if (result.capacityNonPositive) {
      return _Note(
        text: "You're spending more than you earn right now. "
            'Fix the balance before saving for goals.',
      );
    }
    final planA = result.planA;
    if (planA == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('OR SAVE UP FOR IT',
                style: AppTextStyles.microCap.copyWith(
                    color: AppColors.inkSecondary, letterSpacing: 0.8)),
            const Spacer(),
            GestureDetector(
              onTap: onStartGoal,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Start Saving',
                      style: AppTextStyles.buttonSm
                          .copyWith(color: AppColors.primary)),
                  const SizedBox(width: 2),
                  const Icon(Icons.arrow_forward,
                      size: 14, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _PlanRow(
          label: 'Comfortable',
          plan: planA,
          selected: selectedIndex == 0,
          onTap: () => onSelect(0),
        ),
        if (result.planB != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _PlanRow(
            label: 'Faster',
            plan: result.planB!,
            selected: selectedIndex == 1,
            onTap: () => onSelect(1),
          ),
        ],
      ],
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.label,
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final SavePlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final readyBy = DateFormat('MMMM yyyy', 'id_ID').format(plan.readyBy);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySubdued : AppColors.canvasSoft,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.hairline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 20,
                color: selected ? AppColors.primary : AppColors.inkMute,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: AppTextStyles.bodyMd.copyWith(
                            color: selected
                                ? AppColors.primaryDeep
                                : AppColors.inkSecondary)),
                    const SizedBox(height: 2),
                    Text('Ready by $readyBy', style: AppTextStyles.caption),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${plan.monthlyIdr.displayIDR}/mo',
                      style: AppTextStyles.amountMd),
                  Text('${plan.months} months', style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.canvasCream,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Text(text,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.ink)),
    );
  }
}
