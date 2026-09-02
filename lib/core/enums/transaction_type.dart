/// Type of financial transaction.
///
/// Stored on the Firestore `transactions` doc as the snake_case string.
/// - `income` — salary, freelance, transfers in.
/// - `expense` — all spending.
/// - `goalContribution` — deposits to saving goals (excluded from spending insights).
enum TransactionType {
  income,
  expense,
  goalContribution;

  /// Firestore stores the snake_case variant: `goal_contribution`.
  String toStorage() => switch (this) {
        TransactionType.income => 'income',
        TransactionType.expense => 'expense',
        TransactionType.goalContribution => 'goal_contribution',
      };

  /// Parse from the stored snake_case string.
  static TransactionType fromStorage(String value) => switch (value) {
        'income' => TransactionType.income,
        'expense' => TransactionType.expense,
        'goal_contribution' => TransactionType.goalContribution,
        _ => throw ArgumentError('Unknown transaction type: $value'),
      };
}
