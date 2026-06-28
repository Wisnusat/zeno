import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_text_styles.dart';

/// The `pill-tag-soft` component from `zeno-design.md`.
///
/// A subdued indigo, all-caps micro eyebrow used to label sections without
/// competing with the display headline.
class EyebrowTag extends StatelessWidget {
  const EyebrowTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: const ShapeDecoration(
        color: AppColors.primarySubdued,
        shape: StadiumBorder(),
      ),
      child: Text(
        label,
        style: AppTextStyles.microCap.copyWith(
          color: AppColors.primaryDeep,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
