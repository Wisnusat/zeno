import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/date_extensions.dart';

/// `← Juni 2025 →` month navigator. Arrows are disabled at the bounds
/// (`minMonth` = first transaction month, `maxMonth` = current month).
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.month,
    required this.minMonth,
    required this.maxMonth,
    required this.onChanged,
  });

  final DateTime month;
  final DateTime minMonth;
  final DateTime maxMonth;
  final ValueChanged<DateTime> onChanged;

  bool get _canGoBack =>
      DateTime(month.year, month.month).isAfter(minMonth);
  bool get _canGoForward =>
      DateTime(month.year, month.month).isBefore(maxMonth);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Arrow(
          icon: Icons.chevron_left,
          enabled: _canGoBack,
          onTap: () => onChanged(DateTime(month.year, month.month - 1)),
        ),
        Text(month.monthLabelFull, style: AppTextStyles.headingSm),
        _Arrow(
          icon: Icons.chevron_right,
          enabled: _canGoForward,
          onTap: () => onChanged(DateTime(month.year, month.month + 1)),
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: enabled ? onTap : null,
      icon: Icon(icon),
      iconSize: 22,
      color: AppColors.ink,
      disabledColor: AppColors.hairline,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.canvasSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        minimumSize: const Size(40, 40),
      ),
    );
  }
}
