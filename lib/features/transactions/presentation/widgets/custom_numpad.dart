import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';

/// Custom numeric keypad for fast amount entry: digits 1–9, 0, a `.000` key
/// (×1000), and backspace. Money-only — no decimal point (IDR has no cents).
class CustomNumpad extends StatelessWidget {
  const CustomNumpad({
    super.key,
    required this.onDigit,
    required this.onThousands,
    required this.onBackspace,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onThousands;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in const [
          [1, 2, 3],
          [4, 5, 6],
          [7, 8, 9],
        ])
          Row(
            children: [
              for (final d in row)
                _Key(
                  label: '$d',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onDigit(d);
                  },
                ),
            ],
          ),
        Row(
          children: [
            _Key(
              label: '.000',
              muted: true,
              onTap: () {
                HapticFeedback.selectionClick();
                onThousands();
              },
            ),
            _Key(
              label: '0',
              onTap: () {
                HapticFeedback.selectionClick();
                onDigit(0);
              },
            ),
            _Key(
              icon: Icons.backspace_outlined,
              onTap: () {
                HapticFeedback.selectionClick();
                onBackspace();
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    this.label,
    this.icon,
    this.muted = false,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              child: icon != null
                  ? Icon(icon, size: 22, color: AppColors.inkSecondary)
                  : Text(
                      label!,
                      style: AppTextStyles.headingMd.copyWith(
                        fontWeight: FontWeight.w400,
                        color: muted
                            ? AppColors.inkMute
                            : AppColors.ink,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
