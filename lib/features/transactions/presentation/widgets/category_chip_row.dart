import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/extensions/color_extensions.dart';

/// Horizontal, scrollable category chips. Pre-selects the last-used category;
/// the trailing `+` chip is a hook for adding a custom category (Phase 4.x).
class CategoryChipRow extends StatelessWidget {
  const CategoryChipRow({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelect,
    this.onAdd,
  });

  final List<CategoriesTableData> categories;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == categories.length) {
            return _AddChip(onTap: onAdd);
          }
          final c = categories[index];
          return _CategoryChip(
            category: c,
            selected: c.id == selectedId,
            onTap: () => onSelect(c.id),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final CategoriesTableData category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = category.colorHex.toColor();
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: ShapeDecoration(
          color: selected ? AppColors.primarySubdued : AppColors.canvasSoft,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.hairline,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(category.icon, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: AppSpacing.xs),
            Text(
              category.name,
              style: AppTextStyles.buttonSm.copyWith(
                color: selected ? AppColors.primaryDeep : AppColors.inkSecondary,
              ),
            ),
            if (!selected) const SizedBox.shrink(),
            // Small color dot anchors the chip to its category color.
            const SizedBox(width: AppSpacing.xs),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.center,
        decoration: const ShapeDecoration(
          color: AppColors.canvasSoft,
          shape: StadiumBorder(
            side: BorderSide(color: AppColors.hairline),
          ),
        ),
        child: const Icon(Icons.add, size: 18, color: AppColors.inkMute),
      ),
    );
  }
}
