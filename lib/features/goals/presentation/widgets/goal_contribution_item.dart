import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/extensions/int_extensions.dart';

/// A single deposit row in a goal's contribution history.
class GoalContributionItem extends StatelessWidget {
  const GoalContributionItem({super.key, required this.contribution});

  final GoalContributionsTableData contribution;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.budgetComfortableBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add, size: 16, color: AppColors.success),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (contribution.note != null &&
                          contribution.note!.trim().isNotEmpty)
                      ? contribution.note!.trim()
                      : 'Contribution',
                  style: AppTextStyles.bodyMd,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(contribution.contributedAt.transactionDateLabel,
                    style: AppTextStyles.caption),
              ],
            ),
          ),
          Text(
            '+${contribution.amountIdr.formatIDR}',
            style: AppTextStyles.amountMd.copyWith(color: AppColors.success),
          ),
        ],
      ),
    );
  }
}
