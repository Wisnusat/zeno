import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../providers/insights_providers.dart';

/// Month totals: spent, income, and net (teal when positive, red when negative).
class MonthlySummaryCard extends StatelessWidget {
  const MonthlySummaryCard({super.key, required this.summary});

  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final net = summary.netIdr;
    final netPositive = net >= 0;
    final netColor = netPositive ? AppColors.success : AppColors.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _Metric(
                  label: 'Spent',
                  amount: summary.expenseIdr.displayIDR,
                  color: AppColors.ink,
                ),
              ),
              Expanded(
                child: _Metric(
                  label: 'Income',
                  amount: summary.incomeIdr.displayIDR,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(color: AppColors.hairline, height: 1),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Net this month',
                  style: AppTextStyles.bodyMd
                      .copyWith(color: AppColors.inkMute)),
              const Spacer(),
              Text(
                '${netPositive ? '+' : '-'}${net.abs().displayIDR}',
                style: AppTextStyles.amountMd.copyWith(color: netColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: AppTextStyles.microCap.copyWith(
                color: AppColors.inkMute, letterSpacing: 0.8)),
        const SizedBox(height: AppSpacing.xs),
        Text(amount,
            style: AppTextStyles.amountMd.copyWith(color: color)),
      ],
    );
  }
}
