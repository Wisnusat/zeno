import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../providers/insights_providers.dart';
import '../widgets/category_breakdown_bar.dart';
import '../widgets/month_selector.dart';
import '../widgets/monthly_summary_card.dart';
import 'category_detail_screen.dart';

/// Spending insights — month selector, totals, biggest spend, and a ranked
/// category breakdown with month-over-month deltas.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  DateTime get _maxMonth {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void _changeMonth(DateTime month) {
    if (month.isAfter(_maxMonth)) return;
    setState(() => _month = DateTime(month.year, month.month));
  }

  void _openCategory(CategoryBreakdownItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryDetailScreen(
          month: _month,
          categoryId: item.id,
          categoryName: item.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(categoryBreakdownProvider(_month));
    final firstMonth = ref.watch(firstTransactionMonthProvider).valueOrNull;
    final minMonth = firstMonth ?? _maxMonth;

    final hasExpense = data.summary.expenseIdr > 0;
    final hasAnything =
        data.summary.expenseIdr > 0 || data.summary.incomeIdr > 0;

    return SafeArea(
      bottom: false,
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          final v = details.primaryVelocity ?? 0;
          if (v < -200) {
            _changeMonth(DateTime(_month.year, _month.month + 1)); // swipe left
          } else if (v > 200) {
            _changeMonth(DateTime(_month.year, _month.month - 1)); // swipe right
          }
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.huge,
          ),
          children: [
            Text('INSIGHTS',
                style: AppTextStyles.microCap.copyWith(
                    color: AppColors.inkMute, letterSpacing: 0.8)),
            const SizedBox(height: AppSpacing.sm),
            MonthSelector(
              month: _month,
              minMonth: minMonth,
              maxMonth: _maxMonth,
              onChanged: _changeMonth,
            ),
            const SizedBox(height: AppSpacing.lg),
            MonthlySummaryCard(summary: data.summary),
            const SizedBox(height: AppSpacing.xl),
            if (!hasAnything)
              const _EmptyState(
                message: 'Nothing recorded yet this month.',
              )
            else if (!hasExpense)
              _EmptyState(
                message:
                    'Clean slate this month — ${0.displayIDR} spent.',
              )
            else ...[
              if (data.biggest case final CategoryBreakdownItem big) ...[
                _BiggestSpend(item: big),
                const SizedBox(height: AppSpacing.xl),
              ],
              Text('BREAKDOWN',
                  style: AppTextStyles.microCap.copyWith(
                      color: AppColors.inkSecondary, letterSpacing: 0.8)),
              const SizedBox(height: AppSpacing.lg),
              CategoryBreakdownBar(
                items: data.breakdown,
                onTap: _openCategory,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Tap a category to see its transactions',
                  style: AppTextStyles.caption),
            ],
          ],
        ),
      ),
    );
  }
}

class _BiggestSpend extends StatelessWidget {
  const _BiggestSpend({required this.item});

  final CategoryBreakdownItem item;

  @override
  Widget build(BuildContext context) {
    final pct = (item.percent * 100).round();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.canvasCream,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Text(item.icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BIGGEST SPEND',
                    style: AppTextStyles.microCap.copyWith(
                        color: AppColors.lemon, letterSpacing: 0.8)),
                const SizedBox(height: 2),
                Text(item.name, style: AppTextStyles.bodyLg),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(item.totalIdr.displayIDR, style: AppTextStyles.amountMd),
              Text('$pct% of spend', style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.huge,
      ),
      decoration: BoxDecoration(
        color: AppColors.canvasSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          const Icon(Icons.insights_outlined,
              size: 32, color: AppColors.inkMute),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
          ),
        ],
      ),
    );
  }
}
