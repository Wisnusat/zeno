import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../providers/insights_providers.dart';

/// Ranked category bars with month-over-month deltas. Shows the top 5 by spend;
/// any remainder collapses behind a "▼ X more" toggle.
class CategoryBreakdownBar extends StatefulWidget {
  const CategoryBreakdownBar({
    super.key,
    required this.items,
    this.onTap,
  });

  final List<CategoryBreakdownItem> items;
  final void Function(CategoryBreakdownItem item)? onTap;

  @override
  State<CategoryBreakdownBar> createState() => _CategoryBreakdownBarState();
}

class _CategoryBreakdownBarState extends State<CategoryBreakdownBar> {
  static const _collapsedCount = 5;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final showAll = _expanded || items.length <= _collapsedCount;
    final visible = showAll ? items : items.take(_collapsedCount).toList();
    final hiddenCount = items.length - visible.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < visible.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.lg),
          _Row(
            item: visible[i],
            onTap: widget.onTap == null
                ? null
                : () => widget.onTap!(visible[i]),
          ),
        ],
        if (hiddenCount > 0 || _expanded) ...[
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    _expanded ? 'Show less' : '$hiddenCount more',
                    style: AppTextStyles.bodyMd
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, this.onTap});

  final CategoryBreakdownItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = item.colorHex.toColor();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          children: [
            Row(
              children: [
                Text(item.icon, style: const TextStyle(fontSize: 15)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    item.name,
                    style: AppTextStyles.bodyMd,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _DeltaChip(deltaPct: item.deltaPct),
                const SizedBox(width: AppSpacing.sm),
                Text(item.totalIdr.displayIDR, style: AppTextStyles.amountSm),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Stack(
                children: [
                  Container(height: 7, color: AppColors.canvasSoft),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Minimum 4px so a tiny share is still visible.
                      final w = (constraints.maxWidth * item.percent)
                          .clamp(4.0, constraints.maxWidth);
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: w),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Container(
                          height: 7,
                          width: value,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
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

/// Month-over-month delta: red if spent more, teal if less, muted if flat.
class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.deltaPct});

  final double? deltaPct;

  @override
  Widget build(BuildContext context) {
    if (deltaPct == null) return const SizedBox.shrink();
    final pct = (deltaPct! * 100).round();

    final (label, color) = switch (pct) {
      > 0 => ('+$pct%', AppColors.error),
      < 0 => ('$pct%', AppColors.success),
      _ => ('0%', AppColors.inkMute),
    };

    return Text(
      label,
      style: AppTextStyles.caption.copyWith(color: color),
    );
  }
}
