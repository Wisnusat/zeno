import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
// import '../../core/constants/app_text_styles.dart';

/// Small "Saved offline" indicator shown on transactions that haven't synced.
class OfflineBadge extends StatelessWidget {
  const OfflineBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 1,
      ),
      decoration: ShapeDecoration(
        color: AppColors.canvasSoft,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 11,
            color: AppColors.inkMute,
          ),
          const SizedBox(width: 4),
          // Text('Saved offline',
          //     style: AppTextStyles.microCap.copyWith(color: AppColors.inkMute)),
        ],
      ),
    );
  }
}
