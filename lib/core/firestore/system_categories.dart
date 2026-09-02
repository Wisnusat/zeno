/// The 10 preset system categories, seeded once per account into
/// `users/{uid}/categories` with deterministic `sys-*` ids.
///
/// Source: documentation/zeno_database_erd.md → categories (seeded list).
/// `record_transaction_sheet.dart` hard-codes the `sys-salary` id, so these
/// ids must stay stable.
class SystemCategory {
  const SystemCategory(this.id, this.name, this.icon, this.colorHex);
  final String id;
  final String name;
  final String icon;
  final String colorHex;
}

const List<SystemCategory> kSystemCategories = [
  SystemCategory('sys-food', 'Food & drink', '🍔', '#E24B4A'),
  SystemCategory('sys-transport', 'Transport', '🚗', '#378ADD'),
  SystemCategory('sys-bills', 'Bills', '🧾', '#7F77DD'),
  SystemCategory('sys-shopping', 'Shopping', '🛍️', '#D85A30'),
  SystemCategory('sys-entertainment', 'Entertainment', '🎮', '#EF9F27'),
  SystemCategory('sys-health', 'Health', '💊', '#3B6D11'),
  SystemCategory('sys-education', 'Education', '📚', '#185FA5'),
  SystemCategory('sys-travel', 'Travel', '✈️', '#0F6E56'),
  SystemCategory('sys-salary', 'Salary', '💰', '#27500A'),
  SystemCategory('sys-other', 'Other', '📦', '#888780'),
];
