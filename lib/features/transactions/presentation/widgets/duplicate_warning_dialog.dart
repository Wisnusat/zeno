import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';

/// Shown before saving when a near-identical transaction (same amount +
/// category + type) already exists within a day. Lets the user confirm or edit.
class DuplicateWarningDialog extends StatelessWidget {
  const DuplicateWarningDialog({super.key});

  /// Returns true if the user wants to save anyway, false/null otherwise.
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => const DuplicateWarningDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Looks familiar'),
      content: Text(
        'You already logged a very similar transaction recently. '
        'Add this one anyway?',
        style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkSecondary),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Edit'),
        ),
        const SizedBox(width: AppSpacing.sm),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          ),
          child: const Text('Add anyway'),
        ),
      ],
    );
  }
}
