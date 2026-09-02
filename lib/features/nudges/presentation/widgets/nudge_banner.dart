import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/models/models.dart';
import '../../../../core/enums/nudge_type.dart';
import '../../providers/nudge_providers.dart';

/// Top-of-home banner showing the highest-priority undismissed nudge.
class NudgeBanner extends ConsumerWidget {
  const NudgeBanner({super.key, required this.nudge});

  final NudgeLogModel nudge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = NudgeType.values.firstWhere(
      (t) => t.name == nudge.nudgeType,
      orElse: () => NudgeType.dailyBudgetLow,
    );
    final (bg, accent, icon) = _visualsFor(type);
    final message = nudgeMessage(nudge);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.ink),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: () => ref
                .read(nudgeRepositoryProvider)
                .dismiss(nudge.userId, nudge.id),
            behavior: HitTestBehavior.opaque,
            child: Icon(Icons.close, size: 16, color: accent),
          ),
        ],
      ),
    );
  }
}

(Color, Color, IconData) _visualsFor(NudgeType type) {
  switch (type) {
    case NudgeType.negativeBalance:
      return (AppColors.balanceCriticalBg, AppColors.error,
          Icons.warning_amber_rounded);
    case NudgeType.dailyBudgetLow:
    case NudgeType.categoryOverspend:
      return (AppColors.balanceTightBg, const Color(0xFF8A5A12),
          Icons.account_balance_wallet_outlined);
    case NudgeType.unusualSpike:
      return (AppColors.balanceTightBg, const Color(0xFF8A5A12),
          Icons.trending_up_rounded);
    default:
      return (AppColors.primarySubdued, AppColors.primaryDeep,
          Icons.info_outline);
  }
}
