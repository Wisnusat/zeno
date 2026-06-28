/// Spacing tokens — 8px base unit system.
/// Source: documentation/zeno-design.md → spacing section.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 64;
}

/// Border radius tokens.
/// Source: documentation/zeno-design.md → rounded section.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double pill = 9999;
}

/// App-wide business logic constants.
/// Source: documentation/zeno_feature_spec.md → Appendix: Key constants.
abstract final class AppConstants {
  // Money
  static const int maxAmountIdr = 999999999;        // Rp 999,999,999 — hard cap
  static const int abbreviateThreshold = 1000000;   // ≥ 1,000,000 → show "jt" suffix

  // Daily budget thresholds
  static const int defaultDailyFloor = 50000;       // Rp 50,000 — user-configurable
  static const int comfortableDailyBudget = 150000; // Rp 150,000 → green / comfortable state

  // Input limits
  static const int maxNoteLength = 100;             // Max chars for transaction notes
  static const int backdateMaxMonths = 12;          // How far back user can backdate

  // Nudge / notification rules
  static const int maxNudgesPerWeek = 3;
  static const int nudgeCooldownHours = 24;
  static const int nudgeStartHour = 8;              // 8:00 AM local — start of delivery window
  static const int nudgeEndHour = 22;               // 10:00 PM local — end of delivery window

  // Spending analysis
  static const int spikeMultiplier = 3;             // > 3× avg daily = unusual spike
  static const int savingsCapacityPct = 50;         // Use 50% of savings capacity for save-up plan
  static const int maxGoalMonths = 24;              // Cap save-up plan display at 24 months

  // Sync
  static const int syncRetryMaxSeconds = 60;        // Max backoff duration

  // UI / UX
  static const int duplicateWindowDays = 1;         // Flag same amount+category within 1 day
}
