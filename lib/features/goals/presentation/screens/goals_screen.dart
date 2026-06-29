import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../providers/goal_providers.dart';
import '../widgets/goal_card.dart';
import 'goal_detail_screen.dart';
import 'goal_form_sheet.dart';

/// The Goals tab — a list of saving goals with progress, plus a CTA to add one.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(allGoalsProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.huge,
        ),
        children: [
          Row(
            children: [
              Text('GOALS',
                  style: AppTextStyles.microCap.copyWith(
                      color: AppColors.inkMute, letterSpacing: 0.8)),
              const Spacer(),
              TextButton.icon(
                onPressed: () => GoalFormSheet.show(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Saving goals', style: AppTextStyles.displayLg),
          const SizedBox(height: AppSpacing.xl),
          ...switch (goalsAsync) {
            AsyncData(:final value) when value.isEmpty => [
                const _EmptyState(),
              ],
            AsyncData(:final value) => [
                for (final SavingGoalsTableData g in value) ...[
                  GoalCard(
                    goal: g,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GoalDetailScreen(goalId: g.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            _ => [
                for (var i = 0; i < 2; i++) ...[
                  const SkeletonBox(height: 110, radius: AppRadius.lg),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
          },
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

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
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.canvas,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.savings_outlined,
                size: 26, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Set your first goal', style: AppTextStyles.headingSm),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Save toward something specific — Zeno reserves\n'
            'a little from your daily budget each month.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
          ),
          const SizedBox(height: AppSpacing.lg),
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => GoalFormSheet.show(context),
              child: const Text('Create a goal'),
            ),
          ),
        ],
      ),
    );
  }
}
