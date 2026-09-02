import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/models/models.dart';
import '../../../../core/enums/goal_status.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../../home/providers/home_data_providers.dart';
import '../../providers/goal_providers.dart';
import '../widgets/goal_contribution_item.dart';

/// Detail view for a single goal: progress, contribution history, and actions
/// (add contribution, pause/resume, delete).
class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  Future<void> _addContribution(
    BuildContext context,
    WidgetRef ref,
    SavingGoalModel goal,
  ) async {
    final controller = TextEditingController();
    final amount = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.canvas,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          top: AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add contribution', style: AppTextStyles.headingSm),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final v = int.tryParse(
                          controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
                      0;
                  Navigator.of(ctx).pop(v > 0 ? v : null);
                },
                child: const Text('Add'),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );

    if (amount == null) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    try {
      await ref.read(goalRepositoryProvider).addContribution(
            goalId: goal.id,
            userId: userId,
            amountIdr: amount,
          );
      HapticFeedback.mediumImpact();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You need a connection to add to a goal.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalAsync = ref.watch(goalByIdProvider(goalId));
    final contributions =
        ref.watch(goalContributionsProvider(goalId)).valueOrNull ?? const [];

    return goalAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) =>
          const Scaffold(body: Center(child: Text('Could not load goal'))),
      data: (goal) {
        if (goal == null) {
          return const Scaffold(body: Center(child: Text('Goal not found')));
        }
        final progress = goalProgressOf(goal);
        final pct = (progress.pct * 100).round();
        final status = GoalStatus.values
            .firstWhere((s) => s.name == goal.status, orElse: () => GoalStatus.active);
        final paused = status == GoalStatus.paused;
        final completed = status == GoalStatus.completed;

        return Scaffold(
          appBar: AppBar(
            title: Text(goal.name),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) async {
                  final repo = ref.read(goalRepositoryProvider);
                  if (v == 'pause') {
                    await repo.setPaused(goal.userId, goal.id, !paused);
                  } else if (v == 'delete') {
                    await repo.softDelete(goal.userId, goal.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
                itemBuilder: (_) => [
                  if (!completed)
                    PopupMenuItem(
                      value: 'pause',
                      child: Text(paused ? 'Resume' : 'Pause'),
                    ),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.huge,
            ),
            children: [
              _ProgressHero(goal: goal, pct: pct, months: progress.monthsRemaining),
              const SizedBox(height: AppSpacing.xl),
              if (!completed)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _addContribution(context, ref, goal),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add contribution'),
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),
              Text('HISTORY',
                  style: AppTextStyles.microCap.copyWith(
                      color: AppColors.inkSecondary, letterSpacing: 0.8)),
              const SizedBox(height: AppSpacing.sm),
              if (contributions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Text('No contributions yet.',
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.inkMute)),
                )
              else
                for (final GoalContributionModel c in contributions)
                  GoalContributionItem(contribution: c),
            ],
          ),
        );
      },
    );
  }
}

class _ProgressHero extends StatelessWidget {
  const _ProgressHero({
    required this.goal,
    required this.pct,
    required this.months,
  });

  final SavingGoalModel goal;
  final int pct;
  final int months;

  @override
  Widget build(BuildContext context) {
    final done = pct >= 100;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: done
              ? const [Color(0xFF17B98C), Color(0xFF0F6E56)]
              : const [Color(0xFF6E5BFF), Color(0xFF4434D4)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(goal.emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: AppSpacing.sm),
              Text('$pct%',
                  style: AppTextStyles.amountDisplay
                      .copyWith(color: AppColors.onPrimary)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 8,
              backgroundColor: const Color(0x33FFFFFF),
              valueColor: const AlwaysStoppedAnimation(AppColors.onPrimary),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${goal.currentAmountIdr.displayIDR} of '
            '${goal.targetAmountIdr.displayIDR}',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.onPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            done
                ? 'Fully funded — nice work! 🎉'
                : 'About $months ${months == 1 ? "month" : "months"} to go at '
                    '${goal.monthlyTargetIdr.displayIDR}/mo',
            style: AppTextStyles.caption.copyWith(color: const Color(0xCCFFFFFF)),
          ),
        ],
      ),
    );
  }
}
