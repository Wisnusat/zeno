import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../home/presentation/widgets/recent_transaction_item.dart';
import '../../../home/providers/home_data_providers.dart';
import '../../providers/insights_providers.dart';

/// Drill-down: every transaction in one category for the selected month.
class CategoryDetailScreen extends ConsumerWidget {
  const CategoryDetailScreen({
    super.key,
    required this.month,
    required this.categoryId,
    required this.categoryName,
  });

  final DateTime month;
  final String categoryId;
  final String categoryName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txns =
        ref.watch(transactionsByCategoryProvider(month, categoryId));
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final catById = {for (final c in cats) c.id: c};

    return Scaffold(
      appBar: AppBar(
        title: Text('$categoryName · ${month.monthLabel}'),
      ),
      body: txns.isEmpty
          ? Center(
              child: Text(
                'No transactions here this month.',
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.md,
              ),
              itemCount: txns.length,
              separatorBuilder: (_, __) =>
                  const Divider(color: AppColors.hairline, height: 1),
              itemBuilder: (context, i) => RecentTransactionItem(
                txn: txns[i],
                category: catById[txns[i].categoryId],
              ),
            ),
    );
  }
}
