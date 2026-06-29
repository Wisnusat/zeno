import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';

/// One line in the "How it's calculated" breakdown: a label, an optional
/// operator prefix (− / ÷ / =), and a right-aligned value.
class BudgetBreakdownRow extends StatelessWidget {
  const BudgetBreakdownRow({
    super.key,
    required this.label,
    required this.value,
    this.prefix,
    this.emphasized = false,
  });

  final String label;
  final String value;

  /// Operator shown just before the value (e.g. `−`, `÷`, `=`).
  final String? prefix;

  /// The total row (bolder, ink-colored).
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final valueStyle = (emphasized
            ? AppTextStyles.amountMd
            : AppTextStyles.bodyTabular)
        .copyWith(color: emphasized ? AppColors.ink : AppColors.inkSecondary);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Text(
            label,
            style: emphasized
                ? AppTextStyles.bodyMd
                : AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
          ),
          const Spacer(),
          if (prefix != null) ...[
            Text(prefix!,
                style: valueStyle.copyWith(color: AppColors.inkMute)),
            const SizedBox(width: AppSpacing.sm),
          ],
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}
