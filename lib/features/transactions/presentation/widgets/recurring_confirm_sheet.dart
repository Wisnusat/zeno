import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/enums/transaction_type.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../../../core/services/sync_provider.dart';
import '../../../home/providers/home_data_providers.dart';
import '../../providers/recurring_templates_provider.dart';

/// Shown on payday: lists active recurring templates so the user can confirm
/// (or skip individual items) before batch-inserting them as transactions.
class RecurringConfirmSheet extends ConsumerStatefulWidget {
  const RecurringConfirmSheet({super.key, required this.templates});

  final List<RecurringTemplatesTableData> templates;

  /// Opens the sheet if there are templates to confirm.
  static Future<void> show(
    BuildContext context,
    List<RecurringTemplatesTableData> templates,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.canvas,
      builder: (_) => RecurringConfirmSheet(templates: templates),
    );
  }

  @override
  ConsumerState<RecurringConfirmSheet> createState() =>
      _RecurringConfirmSheetState();
}

class _RecurringConfirmSheetState
    extends ConsumerState<RecurringConfirmSheet> {
  late final Set<String> _selected =
      widget.templates.map((t) => t.id).toSet();
  bool _saving = false;

  Future<void> _confirm() async {
    setState(() => _saving = true);
    final chosen =
        widget.templates.where((t) => _selected.contains(t.id)).toList();
    if (chosen.isNotEmpty) {
      await ref
          .read(transactionRepositoryProvider)
          .recordFromTemplates(chosen, DateTime.now());
    }
    await ref.read(recurringPromptProvider.notifier).markPrompted();
    ref.read(syncServiceProvider).flush();
    HapticFeedback.mediumImpact();
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final catById = {for (final c in cats) c.id: c};

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Payday', style: AppTextStyles.displayMd),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Confirm your recurring items for this month. '
              'Untick anything you want to skip.',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
            ),
            const SizedBox(height: AppSpacing.lg),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.templates.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: AppColors.hairline, height: 1),
                itemBuilder: (context, i) {
                  final t = widget.templates[i];
                  final cat = catById[t.categoryId];
                  final isIncome = t.type == TransactionType.income.toSupabase();
                  final selected = _selected.contains(t.id);
                  return InkWell(
                    onTap: () => setState(() {
                      if (selected) {
                        _selected.remove(t.id);
                      } else {
                        _selected.add(t.id);
                      }
                    }),
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            size: 22,
                            color: selected
                                ? AppColors.primary
                                : AppColors.inkMute,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(cat?.icon ?? '📦',
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              (t.note != null && t.note!.trim().isNotEmpty)
                                  ? t.note!.trim()
                                  : (cat?.name ?? 'Transaction'),
                              style: AppTextStyles.bodyMd,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${isIncome ? '+' : '-'}${t.amountIdr.formatIDR}',
                            style: AppTextStyles.amountMd.copyWith(
                              color: isIncome
                                  ? AppColors.success
                                  : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _confirm,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(_selected.isEmpty
                        ? 'Skip all'
                        : 'Add ${_selected.length} '
                            '${_selected.length == 1 ? "item" : "items"}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
