/// Status of a saving goal.
///
/// - `active` — in progress, `monthly_target_idr` is reserved in daily budget.
/// - `completed` — auto-set when `current_amount_idr >= target_amount_idr`.
/// - `paused` — manually paused by user, not reserved in daily budget.
enum GoalStatus {
  active,
  completed,
  paused;
}
