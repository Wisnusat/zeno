import 'package:drift/drift.dart' show Value;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/enums/sync_status.dart';
import '../../../core/enums/transaction_type.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../home/providers/home_data_providers.dart';
import 'last_used_category_provider.dart';

part 'transaction_form_provider.g.dart';

/// Immutable state of the record-transaction form.
class TransactionFormState {
  const TransactionFormState({
    this.amountIdr = 0,
    this.type = TransactionType.expense,
    this.categoryId,
    this.note = '',
    required this.date,
    this.isRecurring = false,
    this.isSaving = false,
  });

  final int amountIdr;
  final TransactionType type;
  final String? categoryId;
  final String note;
  final DateTime date;
  final bool isRecurring;
  final bool isSaving;

  /// Save is allowed only with a positive amount and a chosen category.
  bool get canSave => amountIdr > 0 && categoryId != null && !isSaving;

  TransactionFormState copyWith({
    int? amountIdr,
    TransactionType? type,
    String? categoryId,
    String? note,
    DateTime? date,
    bool? isRecurring,
    bool? isSaving,
  }) {
    return TransactionFormState(
      amountIdr: amountIdr ?? this.amountIdr,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      date: date ?? this.date,
      isRecurring: isRecurring ?? this.isRecurring,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

const _uuid = Uuid();

/// Drives the record-transaction bottom sheet. Writes to Drift first
/// (`sync_status = pending`); the home streams update optimistically.
@riverpod
class TransactionForm extends _$TransactionForm {
  @override
  TransactionFormState build() {
    final now = DateTime.now();
    return TransactionFormState(date: DateTime(now.year, now.month, now.day));
  }

  // --- Amount entry (custom numpad) ---

  /// Append a single digit (0–9), capped at [AppConstants.maxAmountIdr].
  void appendDigit(int digit) {
    final next = state.amountIdr * 10 + digit;
    state = state.copyWith(
      amountIdr: next > AppConstants.maxAmountIdr ? state.amountIdr : next,
    );
  }

  /// The `.000` key — multiply current value by 1000, capped.
  void appendThousands() {
    final next = state.amountIdr * 1000;
    if (state.amountIdr == 0) return;
    state = state.copyWith(
      amountIdr: next > AppConstants.maxAmountIdr ? state.amountIdr : next,
    );
  }

  /// Remove the last digit.
  void backspace() {
    state = state.copyWith(amountIdr: state.amountIdr ~/ 10);
  }

  /// Set the amount directly (used when pre-filling from another flow).
  void setAmount(int amountIdr) {
    final capped =
        amountIdr > AppConstants.maxAmountIdr ? AppConstants.maxAmountIdr : amountIdr;
    state = state.copyWith(amountIdr: capped < 0 ? 0 : capped);
  }

  // --- Field setters ---

  /// Switch type. Clears the selected category — expense and income use
  /// different categories, so the previous pick rarely carries over.
  void setType(TransactionType type) {
    if (type == state.type) return;
    state = TransactionFormState(
      amountIdr: state.amountIdr,
      type: type,
      categoryId: null,
      note: state.note,
      date: state.date,
      isRecurring: state.isRecurring,
    );
  }
  void setCategory(String categoryId) =>
      state = state.copyWith(categoryId: categoryId);
  void setNote(String note) =>
      state = state.copyWith(note: note.truncate(AppConstants.maxNoteLength));
  void setDate(DateTime date) =>
      state = state.copyWith(date: DateTime(date.year, date.month, date.day));
  void toggleRecurring() =>
      state = state.copyWith(isRecurring: !state.isRecurring);

  void reset() {
    final now = DateTime.now();
    state = TransactionFormState(date: DateTime(now.year, now.month, now.day));
  }

  // --- Persistence ---

  /// Whether a near-identical transaction already exists (same amount +
  /// category + type within a day). Used to warn before saving.
  Future<bool> hasDuplicate() async {
    final userId = ref.read(currentUserIdProvider);
    final categoryId = state.categoryId;
    if (userId == null || categoryId == null) return false;
    return ref.read(transactionRepositoryProvider).hasPotentialDuplicate(
          userId: userId,
          amountIdr: state.amountIdr,
          categoryId: categoryId,
          type: state.type.toSupabase(),
          date: state.date,
        );
  }

  /// Validate and insert the transaction into Drift. Returns true on success.
  Future<bool> save() async {
    final userId = ref.read(currentUserIdProvider);
    final categoryId = state.categoryId;
    if (!state.canSave || userId == null || categoryId == null) return false;

    state = state.copyWith(isSaving: true);
    final now = DateTime.now();

    await ref.read(transactionRepositoryProvider).insert(
          TransactionsTableCompanion.insert(
            id: _uuid.v4(),
            userId: userId,
            amountIdr: state.amountIdr,
            type: state.type.toSupabase(),
            categoryId: categoryId,
            transactionDate: state.date,
            note: Value(state.note.trimToNull),
            isRecurring: Value(state.isRecurring),
            syncStatus: Value(SyncStatus.pending.name),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    // If flagged recurring, also create a template for the payday batch flow.
    if (state.isRecurring) {
      await ref.read(transactionRepositoryProvider).insertTemplate(
            userId: userId,
            amountIdr: state.amountIdr,
            type: state.type.toSupabase(),
            categoryId: categoryId,
            note: state.note.trimToNull,
            dayOfMonth: state.date.day,
          );
    }

    // Remember the category for next time.
    await ref.read(lastUsedCategoryProvider.notifier).set(categoryId);
    return true;
  }
}
