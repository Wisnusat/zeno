/// Nudge / notification trigger type.
///
/// Priority order (1 = highest, sent first if multiple trigger simultaneously):
/// 1. [negativeBalance]
/// 2. [dailyBudgetLow]
/// 3. [categoryOverspend]
/// 4. [unusualSpike] / [paydayReminder]
/// 5. [goalMilestone]
/// 6. [positiveReinforcement]
/// 7. [reengagement]
enum NudgeType {
  /// Balance < 0. Bypasses all frequency caps.
  negativeBalance,

  /// Daily budget < `daily_floor_idr`. Max 1/day.
  dailyBudgetLow,

  /// Category spend ≥ 80% of `monthly_budget_idr`. Once per category per month.
  categoryOverspend,

  /// Single transaction > 3× avg daily spend. Max 1/day.
  unusualSpike,

  /// 1st of month (or `payday_day`) at 9 AM. Once per month.
  paydayReminder,

  /// Goal reaches 25%, 50%, 75%, or 100%. Once per milestone per goal.
  goalMilestone,

  /// End of month: balance > prior month closing. Once per month.
  positiveReinforcement,

  /// User inactive 7+ days. Once per inactivity window.
  reengagement;

  /// Priority rank (lower = higher priority). Used to pick which nudge to send
  /// when multiple conditions are true simultaneously.
  int get priority => switch (this) {
        NudgeType.negativeBalance => 1,
        NudgeType.dailyBudgetLow => 2,
        NudgeType.categoryOverspend => 3,
        NudgeType.unusualSpike => 4,
        NudgeType.paydayReminder => 4,
        NudgeType.goalMilestone => 5,
        NudgeType.positiveReinforcement => 6,
        NudgeType.reengagement => 7,
      };

  /// Whether this nudge type bypasses the 24h / 3-per-week frequency cap.
  bool get bypassesFrequencyCap => this == NudgeType.negativeBalance ||
      this == NudgeType.goalMilestone; // 100% milestone is a celebration
}
