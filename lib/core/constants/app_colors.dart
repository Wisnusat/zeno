import 'package:flutter/material.dart';

/// Color tokens — Zeno design system (Stripi-inspired).
///
/// Source: `documentation/zeno-design.md`
///
/// Usage rule: never use a raw `Color()` hex anywhere in the UI layer.
/// Always reference a token from this class.
abstract final class AppColors {
  // -------------------------------------------------------------------------
  // Brand / Primary — indigo
  // -------------------------------------------------------------------------

  /// Signature CTA color. Filled-pill button, link emphasis, gradient anchor.
  static const Color primary = Color(0xFF533AFD);

  /// Deeper indigo — gradient mid-stop, soft press alternative.
  static const Color primaryDeep = Color(0xFF4434D4);

  /// Pressed state for primary button.
  static const Color primaryPress = Color(0xFF2E2B8C);

  /// Lighter indigo — product-UI accents, chart highlights.
  static const Color primarySoft = Color(0xFF665EFD);

  /// Pale indigo fill — soft tag / chip background.
  static const Color primarySubdued = Color(0xFFB9B9F9);

  // -------------------------------------------------------------------------
  // Dark surfaces
  // -------------------------------------------------------------------------

  /// Deep navy — featured pricing tier, dashboard chrome, dark cards.
  static const Color brandDark900 = Color(0xFF1C1E54);

  // -------------------------------------------------------------------------
  // Surface / Canvas
  // -------------------------------------------------------------------------

  /// Default page and scaffold background.
  static const Color canvas = Color(0xFFFFFFFF);

  /// Cool-tinted off-white — section / feature band backgrounds.
  static const Color canvasSoft = Color(0xFFF6F9FC);

  /// Warm cream — accent card backgrounds, warm interlude sections.
  static const Color canvasCream = Color(0xFFF5E9D4);

  // -------------------------------------------------------------------------
  // Text / Ink
  // -------------------------------------------------------------------------

  /// Default body text — deep navy, never pure black.
  static const Color ink = Color(0xFF0D253D);

  /// Secondary body text on white.
  static const Color inkSecondary = Color(0xFF273951);

  /// Helper text, captions, table labels.
  static const Color inkMute = Color(0xFF64748D);

  /// Text on primary / dark-navy surfaces.
  static const Color onPrimary = Color(0xFFFFFFFF);

  // -------------------------------------------------------------------------
  // Borders / Hairlines
  // -------------------------------------------------------------------------

  /// 1px card and table borders.
  static const Color hairline = Color(0xFFE3E8EE);

  /// Slightly cooler hairline for form inputs.
  static const Color hairlineInput = Color(0xFFA8C3DE);

  // -------------------------------------------------------------------------
  // Gradient accents (mesh backdrop only — never buttons or body text)
  // -------------------------------------------------------------------------

  static const Color ruby = Color(0xFFEA2261);
  static const Color magenta = Color(0xFFF96BEE);
  static const Color lemon = Color(0xFF9B6829);

  // -------------------------------------------------------------------------
  // Balance card semantic states (feature spec §2)
  // -------------------------------------------------------------------------

  /// Normal — balance ≥ 20% of monthly income.
  static const Color balanceNormalBg = Color(0xFFEEEDFE);

  /// Tight — balance 10–20% of monthly income.
  static const Color balanceTightBg = Color(0xFFFAEEDA);

  /// Critical — balance < 10% of monthly income.
  static const Color balanceCriticalBg = Color(0xFFFCEBEB);

  /// Payday — income logged on 1st or ahead of last month.
  static const Color balancePaydayBg = Color(0xFFE1F5EE);

  /// Negative — text color when balance < 0.
  static const Color balanceNegativeText = Color(0xFF501313);

  // -------------------------------------------------------------------------
  // Daily budget meter states (feature spec §7)
  // -------------------------------------------------------------------------

  /// Comfortable — dailyBudget ≥ Rp 150,000.
  static const Color budgetComfortableBg = Color(0xFFE1F5EE);

  /// Mindful — dailyBudget ≥ floor but < 150,000.
  static const Color budgetMindfulBg = Color(0xFFFAEEDA);

  /// Tight — dailyBudget > 0 but < floor.
  static const Color budgetTightBg = Color(0xFFFCEBEB);

  // -------------------------------------------------------------------------
  // General semantic status
  // -------------------------------------------------------------------------

  static const Color success = Color(0xFF0F6E56);
  static const Color warning = Color(0xFFEF9F27);
  static const Color error = Color(0xFFE24B4A);
  static const Color info = Color(0xFF378ADD);

  // -------------------------------------------------------------------------
  // System category colors (seeded from ERD — categories table)
  // -------------------------------------------------------------------------

  static const Color catFoodDrink = Color(0xFFE24B4A);
  static const Color catTransport = Color(0xFF378ADD);
  static const Color catBills = Color(0xFF7F77DD);
  static const Color catShopping = Color(0xFFD85A30);
  static const Color catEntertainment = Color(0xFFEF9F27);
  static const Color catHealth = Color(0xFF3B6D11);
  static const Color catEducation = Color(0xFF185FA5);
  static const Color catTravel = Color(0xFF0F6E56);
  static const Color catSalary = Color(0xFF27500A);
  static const Color catOther = Color(0xFF888780);

  // -------------------------------------------------------------------------
  // Elevation shadows (design spec elevation system)
  // -------------------------------------------------------------------------

  /// Level 1 — subtle card lift on white canvas.
  static const List<BoxShadow> shadowLevel1 = [
    BoxShadow(
      color: Color(0x14003770), // rgba(0,55,112,0.08)
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];

  /// Level 2 — floating panels, modal chrome, bottom sheets.
  static const List<BoxShadow> shadowLevel2 = [
    BoxShadow(
      color: Color(0x14003770), // rgba(0,55,112,0.08)
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x0A003770), // rgba(0,55,112,0.04)
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];
}
