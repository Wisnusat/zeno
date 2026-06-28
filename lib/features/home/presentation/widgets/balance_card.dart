import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../providers/balance_summary_provider.dart';

/// The hero card on the home dashboard. Renders one of six visual states and
/// the month's income / spend split. Tapping it opens the daily budget screen.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.summary,
    this.onTap,
    this.hidden = false,
    this.onToggleHidden,
  });

  final BalanceSummary summary;
  final VoidCallback? onTap;

  /// When true, all amounts are masked (`Rp ••••`).
  final bool hidden;
  final VoidCallback? onToggleHidden;

  static const _mask = 'Rp ••••••';

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(summary.state);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: palette.gradient,
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: palette.glow.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'TOTAL BALANCE',
                    style: AppTextStyles.microCap.copyWith(
                      color: palette.muted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const Spacer(),
                  if (onToggleHidden != null)
                    GestureDetector(
                      onTap: onToggleHidden,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: Icon(
                          hidden
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                          color: palette.muted,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                hidden ? _mask : summary.balanceIdr.displayIDR,
                style: AppTextStyles.amountDisplay.copyWith(
                  color: palette.foreground,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${summary.month.monthLabelFull} · '
                '${summary.daysRemaining} '
                '${summary.daysRemaining == 1 ? "day" : "days"} left',
                style: AppTextStyles.caption.copyWith(color: palette.muted),
              ),
              if (summary.message != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  summary.message!,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: palette.foreground,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Divider(color: palette.divider, height: 1),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: _SplitColumn(
                      label: 'Income',
                      amount: summary.incomeIdr,
                      icon: Icons.south_west,
                      iconColor: palette.foreground,
                      palette: palette,
                      hidden: hidden,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 34,
                    color: palette.divider,
                  ),
                  Expanded(
                    child: _SplitColumn(
                      label: 'Spent',
                      amount: summary.spendIdr,
                      icon: Icons.north_east,
                      iconColor: palette.foreground,
                      palette: palette,
                      hidden: hidden,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplitColumn extends StatelessWidget {
  const _SplitColumn({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
    required this.palette,
    this.hidden = false,
    this.alignEnd = false,
  });

  final String label;
  final int amount;
  final IconData icon;
  final Color iconColor;
  final _BalancePalette palette;
  final bool hidden;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: AppSpacing.xs),
            Text(label, style: AppTextStyles.caption.copyWith(
              color: palette.muted,
            )),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          hidden ? 'Rp ••••' : amount.displayIDR,
          style: AppTextStyles.amountMd.copyWith(color: palette.foreground),
        ),
      ],
    );
  }
}

class _BalancePalette {
  const _BalancePalette({
    required this.gradient,
    required this.glow,
    required this.foreground,
    required this.muted,
    required this.divider,
  });

  /// Bold diagonal gradient fill (top-left → bottom-right).
  final List<Color> gradient;

  /// Tint used for the card's soft drop shadow.
  final Color glow;
  final Color foreground;
  final Color muted;
  final Color divider;
}

// White-on-color helpers shared by the bold states.
const _onColorMuted = Color(0xCCFFFFFF); // white @ 80%
const _onColorDivider = Color(0x33FFFFFF); // white @ 20%

_BalancePalette _paletteFor(BalanceCardState state) {
  switch (state) {
    case BalanceCardState.normal:
      // Brand indigo — the hero, signature color.
      return const _BalancePalette(
        gradient: [Color(0xFF6E5BFF), Color(0xFF4434D4)],
        glow: AppColors.primary,
        foreground: AppColors.onPrimary,
        muted: _onColorMuted,
        divider: _onColorDivider,
      );
    case BalanceCardState.payday:
      // Celebratory teal-green.
      return const _BalancePalette(
        gradient: [Color(0xFF17B98C), Color(0xFF0F6E56)],
        glow: Color(0xFF0F6E56),
        foreground: AppColors.onPrimary,
        muted: _onColorMuted,
        divider: _onColorDivider,
      );
    case BalanceCardState.tight:
      // Warm amber alert.
      return const _BalancePalette(
        gradient: [Color(0xFFF6B43E), Color(0xFFD9851A)],
        glow: AppColors.warning,
        foreground: AppColors.onPrimary,
        muted: _onColorMuted,
        divider: _onColorDivider,
      );
    case BalanceCardState.critical:
      // Hot red-orange.
      return const _BalancePalette(
        gradient: [Color(0xFFF05A4F), Color(0xFFC9302F)],
        glow: AppColors.error,
        foreground: AppColors.onPrimary,
        muted: _onColorMuted,
        divider: _onColorDivider,
      );
    case BalanceCardState.negative:
      // Deep, serious red.
      return const _BalancePalette(
        gradient: [Color(0xFF8E2B2B), Color(0xFF501313)],
        glow: Color(0xFF501313),
        foreground: AppColors.onPrimary,
        muted: _onColorMuted,
        divider: _onColorDivider,
      );
    case BalanceCardState.newUser:
      // Inviting soft indigo for first-run.
      return const _BalancePalette(
        gradient: [Color(0xFF8779FF), Color(0xFF5B43FF)],
        glow: AppColors.primarySoft,
        foreground: AppColors.onPrimary,
        muted: _onColorMuted,
        divider: _onColorDivider,
      );
  }
}
