import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../providers/balance_summary_provider.dart';

/// The "Top spending" section — up to three ranked category bars whose fill
/// width is the category's share of total expenses.
class TopCategoriesBar extends StatelessWidget {
  const TopCategoriesBar({super.key, required this.categories, this.onTap});

  final List<TopCategory> categories;
  final void Function(TopCategory category)? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < categories.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          _CategoryRow(
            category: categories[i],
            onTap: onTap == null ? null : () => onTap!(categories[i]),
          ),
        ],
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, this.onTap});

  final TopCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = category.colorHex.toColor();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          children: [
            Row(
              children: [
                Text(category.icon, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    category.name,
                    style: AppTextStyles.bodyMd,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  category.totalIdr.displayIDR,
                  style: AppTextStyles.amountSm,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // Bar track + animated fill.
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Stack(
                children: [
                  Container(height: 6, color: AppColors.canvasSoft),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: category.percent),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Container(
                          height: 6,
                          width: constraints.maxWidth * value,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
