import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/enums/transaction_type.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../../../core/services/sync_provider.dart';
import '../../providers/transaction_form_provider.dart';
import '../../../home/providers/home_data_providers.dart';
import '../../../nudges/providers/nudge_providers.dart';
import '../../providers/last_used_category_provider.dart';
import 'category_chip_row.dart';
import 'custom_numpad.dart';
import 'duplicate_warning_dialog.dart';

/// Fast-entry bottom sheet for recording a transaction. Target: < 5 taps.
class RecordTransactionSheet extends ConsumerStatefulWidget {
  const RecordTransactionSheet({
    super.key,
    this.prefillAmountIdr,
    this.prefillNote,
    this.prefillType,
  });

  final int? prefillAmountIdr;
  final String? prefillNote;
  final TransactionType? prefillType;

  /// Opens the sheet. Optional pre-fill is used by the "Record purchase" flow
  /// from the affordability screen. The form is reset + pre-filled inside the
  /// sheet's initState (not here) — the provider is autoDispose, so mutating it
  /// before the sheet listens would be discarded.
  static Future<void> show(
    BuildContext context,
    WidgetRef ref, {
    int? amountIdr,
    String? note,
    TransactionType? type,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.canvas,
      builder:
          (_) => RecordTransactionSheet(
            prefillAmountIdr: amountIdr,
            prefillNote: note,
            prefillType: type,
          ),
    );
  }

  @override
  ConsumerState<RecordTransactionSheet> createState() =>
      _RecordTransactionSheetState();
}

class _RecordTransactionSheetState extends ConsumerState<RecordTransactionSheet>
    with SingleTickerProviderStateMixin {
  final _noteController = TextEditingController();
  late final AnimationController _checkController;
  bool _showCheck = false;
  bool _preselected = false;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _noteController.text = widget.prefillNote ?? '';
    // Provider mutation isn't allowed during initState — defer to after the
    // first frame. Lands on the provider this sheet keeps alive (autoDispose).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(transactionFormProvider.notifier);
      notifier.reset();
      if (widget.prefillType != null) notifier.setType(widget.prefillType!);
      if (widget.prefillAmountIdr != null) {
        notifier.setAmount(widget.prefillAmountIdr!);
      }
      if (widget.prefillNote != null) notifier.setNote(widget.prefillNote!);
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  void _maybePreselectCategory(List categories) {
    if (_preselected || categories.isEmpty) return;
    _preselected = true;
    final lastUsed = ref.read(lastUsedCategoryProvider).valueOrNull;
    final exists = categories.any((c) => c.id == lastUsed);
    final id = (lastUsed != null && exists) ? lastUsed : categories.first.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(transactionFormProvider.notifier).setCategory(id as String);
    });
  }

  Future<void> _onSave() async {
    final notifier = ref.read(transactionFormProvider.notifier);
    final savedAmount = ref.read(transactionFormProvider).amountIdr;

    if (await notifier.hasDuplicate()) {
      if (!mounted) return;
      final proceed = await DuplicateWarningDialog.show(context);
      if (proceed != true) return;
    }

    final ok = await notifier.save();
    if (!ok || !mounted) return;

    // Best-effort immediate sync (no-op when offline; queue flushes later).
    ref.read(syncServiceProvider).flush();
    // Evaluate nudges against the just-saved transaction.
    ref.read(nudgeEngineProvider.notifier).evaluateOnSave(savedAmount);
    HapticFeedback.mediumImpact();
    setState(() => _showCheck = true);
    await _checkController.forward();
    await Future.delayed(const Duration(milliseconds: 250));
    if (mounted) Navigator.of(context).maybePop();
  }

  /// Switch type and auto-pick a sensible default category:
  /// income → Salary, expense → last-used (or first non-salary).
  void _onTypeChanged(
    TransactionType type,
    List<CategoriesTableData> categories,
  ) {
    final notifier = ref.read(transactionFormProvider.notifier);
    notifier.setType(type); // clears the current category
    if (categories.isEmpty) return;

    final String pick;
    if (type == TransactionType.income) {
      pick =
          categories
              .firstWhere(
                (c) => c.id == 'sys-salary' || c.name.toLowerCase() == 'salary',
                orElse: () => categories.first,
              )
              .id;
    } else {
      final lastUsed = ref.read(lastUsedCategoryProvider).valueOrNull;
      final lastIsExpense =
          lastUsed != null &&
          lastUsed != 'sys-salary' &&
          categories.any((c) => c.id == lastUsed);
      pick =
          lastIsExpense
              ? lastUsed
              : categories
                  .firstWhere(
                    (c) => c.id != 'sys-salary',
                    orElse: () => categories.first,
                  )
                  .id;
    }
    notifier.setCategory(pick);
  }

  Future<void> _pickDate() async {
    final form = ref.read(transactionFormProvider);
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: form.date,
      firstDate: DateTime(now.year, now.month - AppConstants.backdateMaxMonths),
      lastDate: now, // no future dates
    );
    if (picked != null) {
      ref.read(transactionFormProvider.notifier).setDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(transactionFormProvider);
    final notifier = ref.read(transactionFormProvider.notifier);
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    _maybePreselectCategory(categories);

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      // Guard against losing an in-progress entry on accidental dismissal.
      canPop: form.amountIdr == 0 || _showCheck,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final discard = await _confirmDiscard();
        if (discard && mounted) navigator.pop();
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.9,
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSpacing.sm),
                          _TypeToggle(
                            type: form.type,
                            onChanged: (t) => _onTypeChanged(t, categories),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Center(
                            child: Text(
                              form.amountIdr.formatIDR,
                              style: AppTextStyles.amountDisplay.copyWith(
                                color:
                                    form.amountIdr == 0
                                        ? AppColors.inkMute
                                        : (form.type == TransactionType.income
                                            ? AppColors.success
                                            : AppColors.ink),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          CategoryChipRow(
                            categories: categories,
                            selectedId: form.categoryId,
                            onSelect: notifier.setCategory,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          TextField(
                            controller: _noteController,
                            onChanged: notifier.setNote,
                            maxLength: AppConstants.maxNoteLength,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Add a note (optional)',
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _DateRecurringRow(
                            dateLabel: form.date.transactionDateLabel,
                            isRecurring: form.isRecurring,
                            onPickDate: _pickDate,
                            onToggleRecurring: notifier.toggleRecurring,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        CustomNumpad(
                          onDigit: notifier.appendDigit,
                          onThousands: notifier.appendThousands,
                          onBackspace: notifier.backspace,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: form.canSave ? _onSave : null,
                            child: Text(
                              form.type == TransactionType.income
                                  ? 'Save income'
                                  : 'Save expense',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_showCheck) _SaveCheckOverlay(controller: _checkController),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDiscard() async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Discard entry?'),
            content: const Text('Your amount and details will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Keep editing'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  'Discard',
                  style: AppTextStyles.bodyMd.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
    );
    return result ?? false;
  }
}

/// Expense / Income segmented toggle with a sliding thumb.
class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.type, required this.onChanged});

  final TransactionType type;
  final ValueChanged<TransactionType> onChanged;

  static const _duration = Duration(milliseconds: 240);
  static const _curve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final isExpense = type == TransactionType.expense;
    return Container(
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: const ShapeDecoration(
        color: AppColors.canvasSoft,
        shape: StadiumBorder(),
      ),
      child: Stack(
        children: [
          // Sliding thumb.
          AnimatedAlign(
            duration: _duration,
            curve: _curve,
            alignment: isExpense ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: ShapeDecoration(
                  color: AppColors.canvas,
                  shape: const StadiumBorder(),
                  shadows: AppColors.shadowLevel1,
                ),
              ),
            ),
          ),
          Row(
            children: [
              _segment('Expense', TransactionType.expense, isExpense),
              _segment('Income', TransactionType.income, !isExpense),
            ],
          ),
        ],
      ),
    );
  }

  Widget _segment(String label, TransactionType value, bool selected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: _duration,
            curve: _curve,
            style: AppTextStyles.buttonSm.copyWith(
              color: selected ? AppColors.ink : AppColors.inkMute,
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

class _DateRecurringRow extends StatelessWidget {
  const _DateRecurringRow({
    required this.dateLabel,
    required this.isRecurring,
    required this.onPickDate,
    required this.onToggleRecurring,
  });

  final String dateLabel;
  final bool isRecurring;
  final VoidCallback onPickDate;
  final VoidCallback onToggleRecurring;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onPickDate,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.inkSecondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(dateLabel, style: AppTextStyles.bodyMd),
              ],
            ),
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onToggleRecurring,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Icon(
                  isRecurring ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 18,
                  color: isRecurring ? AppColors.primary : AppColors.inkMute,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text('Monthly', style: AppTextStyles.bodyMd),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Brief checkmark confirmation played after a successful save.
class _SaveCheckOverlay extends StatelessWidget {
  const _SaveCheckOverlay({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final scale = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutBack,
    );
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.canvas.withValues(alpha: 0.85),
        child: Center(
          child: ScaleTransition(
            scale: scale,
            child: Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.onPrimary,
                size: 38,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
