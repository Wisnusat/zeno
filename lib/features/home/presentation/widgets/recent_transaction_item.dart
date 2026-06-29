import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/enums/sync_status.dart';
import '../../../../core/enums/transaction_type.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../../../shared/widgets/offline_badge.dart';

/// A single row in the "Recent" list — category glyph, name/note, date, and the
/// signed amount (green for income, ink for expense).
class RecentTransactionItem extends StatelessWidget {
  const RecentTransactionItem({
    super.key,
    required this.txn,
    required this.category,
    this.onTap,
  });

  final TransactionsTableData txn;
  final CategoriesTableData? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = txn.type == TransactionType.income.toSupabase();
    final amountColor = isIncome ? AppColors.success : AppColors.ink;
    final sign = isIncome ? '+' : '-';
    final glyphColor = (category?.colorHex ?? '#888780').toColor();

    final title =
        (txn.note != null && txn.note!.trim().isNotEmpty)
            ? txn.note!.trim()
            : (category?.name ?? 'Transaction');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: glyphColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                category?.icon ?? '📦',
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Row(
                    children: [
                      Text(
                        txn.transactionDate.transactionDateLabel,
                        style: AppTextStyles.caption,
                      ),
                      if (txn.syncStatus == SyncStatus.pending.name) ...[
                        const SizedBox(width: AppSpacing.sm),
                        const OfflineBadge(),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '$sign${txn.amountIdr.formatIDR}',
              style: AppTextStyles.amountMd.copyWith(color: amountColor),
            ),
          ],
        ),
      ),
    );
  }
}
