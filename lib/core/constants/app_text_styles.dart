import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography system — Zeno (Stripi-inspired).
///
/// Font: **Inter** at weight 300 — open-source substitute for proprietary Sohne.
/// Source: documentation/zeno-design.md → typography section.
///
/// Key rules from the design doc:
/// - Display tiers: always weight 300, negative letter-spacing.
/// - Money / numeric cells: use [bodyTabular], [amountDisplay], [amountMd], or
///   [amountSm] — these enable `tnum` (tabular figures) so digits align in columns.
/// - All styles enable `ss01` (single-story 'a') where Inter supports it.
abstract final class AppTextStyles {
  // OpenType feature sets
  static const _tnum = [FontFeature('tnum')]; // Tabular figures — money/numerics
  static const _ss01 = [FontFeature('ss01')]; // Stylistic set 01

  // -------------------------------------------------------------------------
  // Display — thin weight, tight negative tracking (editorial signature)
  // -------------------------------------------------------------------------

  /// 56px / w300 / ls -1.4 — hero headline
  static TextStyle get displayXxl => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 56,
        fontWeight: FontWeight.w300,
        height: 1.03,
        letterSpacing: -1.4,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  /// 48px / w300 / ls -0.96 — section opener
  static TextStyle get displayXl => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 48,
        fontWeight: FontWeight.w300,
        height: 1.15,
        letterSpacing: -0.96,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  /// 32px / w300 / ls -0.64 — card title, sub-section
  static TextStyle get displayLg => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 32,
        fontWeight: FontWeight.w300,
        height: 1.1,
        letterSpacing: -0.64,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  /// 26px / w300 / ls -0.26 — compact card title
  static TextStyle get displayMd => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 26,
        fontWeight: FontWeight.w300,
        height: 1.12,
        letterSpacing: -0.26,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  // -------------------------------------------------------------------------
  // Heading
  // -------------------------------------------------------------------------

  /// 22px / w300 / ls -0.22 — pricing tier name, screen title
  static TextStyle get headingLg => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 22,
        fontWeight: FontWeight.w300,
        height: 1.1,
        letterSpacing: -0.22,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  /// 20px / w300 / ls -0.2 — section sub-heading
  static TextStyle get headingMd => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 20,
        fontWeight: FontWeight.w300,
        height: 1.2,
        letterSpacing: -0.3,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  /// 18px / w300 — mini-section label
  static TextStyle get headingSm => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 18,
        fontWeight: FontWeight.w300,
        height: 1.25,
        letterSpacing: -0.2,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  // -------------------------------------------------------------------------
  // Body
  // -------------------------------------------------------------------------

  /// 16px / w300 — marketing body lead, form labels
  static TextStyle get bodyLg => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w300,
        height: 1.4,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  /// 15px / w300 — default UI body text
  static TextStyle get bodyMd => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        fontWeight: FontWeight.w300,
        height: 1.4,
        color: AppColors.ink,
        fontFeatures: _ss01,
      );

  /// 14px / w300 / tnum — money & numeric table cells.
  /// Use for any text that renders a currency amount or count.
  static TextStyle get bodyTabular => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w300,
        height: 1.4,
        letterSpacing: -0.42,
        color: AppColors.ink,
        fontFeatures: _tnum,
      );

  // -------------------------------------------------------------------------
  // Button
  // -------------------------------------------------------------------------

  /// 16px / w400 — primary pill button label
  static TextStyle get buttonMd => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.0,
        color: AppColors.onPrimary,
      );

  /// 14px / w400 — compact pill button label
  static TextStyle get buttonSm => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.0,
        color: AppColors.onPrimary,
      );

  // -------------------------------------------------------------------------
  // Caption / Micro
  // -------------------------------------------------------------------------

  /// 13px / w400 / tnum — helper text, table labels, dates
  static TextStyle get caption => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        letterSpacing: -0.39,
        color: AppColors.inkMute,
        fontFeatures: _tnum,
      );

  /// 11px / w300 — fine print
  static TextStyle get micro => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 11,
        fontWeight: FontWeight.w300,
        height: 1.4,
        color: AppColors.inkMute,
        fontFeatures: _ss01,
      );

  /// 10px / w400 — all-caps eyebrow label, pill tag text
  static TextStyle get microCap => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 10,
        fontWeight: FontWeight.w400,
        height: 1.15,
        letterSpacing: 0.1,
        color: AppColors.inkMute,
        fontFeatures: _ss01,
      );

  // -------------------------------------------------------------------------
  // Money display — Zeno-specific additions
  // Tabular figures always on — digits must align in transaction lists.
  // -------------------------------------------------------------------------

  /// 36px / w300 / tnum / ls -1.2 — balance card hero amount
  static TextStyle get amountDisplay => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 36,
        fontWeight: FontWeight.w300,
        height: 1.05,
        letterSpacing: -1.2,
        color: AppColors.ink,
        fontFeatures: _tnum,
      );

  /// 16px / w500 / tnum / ls -0.32 — transaction row amounts
  static TextStyle get amountMd => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: -0.32,
        color: AppColors.ink,
        fontFeatures: _tnum,
      );

  /// 14px / w500 / tnum / ls -0.28 — category totals, pills
  static TextStyle get amountSm => const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: -0.28,
        color: AppColors.ink,
        fontFeatures: _tnum,
      );
}
