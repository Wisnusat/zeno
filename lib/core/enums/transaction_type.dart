/// Type of financial transaction.
///
/// Used in both Drift (local) and Supabase (remote) as an enum column.
/// - `income` — salary, freelance, transfers in.
/// - `expense` — all spending.
/// - `goalContribution` — deposits to saving goals (excluded from spending insights).
enum TransactionType {
  income,
  expense,
  goalContribution;

  /// Supabase stores the snake_case variant: `goal_contribution`.
  String toSupabase() => switch (this) {
        TransactionType.income => 'income',
        TransactionType.expense => 'expense',
        TransactionType.goalContribution => 'goal_contribution',
      };

  /// Parse from Supabase snake_case string.
  static TransactionType fromSupabase(String value) => switch (value) {
        'income' => TransactionType.income,
        'expense' => TransactionType.expense,
        'goal_contribution' => TransactionType.goalContribution,
        _ => throw ArgumentError('Unknown transaction type: $value'),
      };
}
