import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/balance_summary_provider.dart';
import '../../providers/balance_visibility_provider.dart';
import '../../providers/home_data_providers.dart';
import '../../../daily_budget/providers/daily_budget_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/recent_transaction_item.dart';
import '../widgets/safe_to_spend_pill.dart';
import '../widgets/top_categories_bar.dart';

/// The home dashboard — most-viewed screen. Answers "where am I financially
/// right now?" at a glance: balance, daily safe-to-spend, top spending, and
/// recent activity. All data is read locally from Drift via providers.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Seed system categories once (no-op after first run).
    ref.watch(ensureCategoriesSeededProvider);

    final summary = ref.watch(balanceSummaryProvider);
    final budget = ref.watch(dailyBudgetProvider);
    final topCats = ref.watch(topCategoriesProvider);
    final recent = ref.watch(recentTransactionsProvider).valueOrNull ?? const [];
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final catById = {for (final c in cats) c.id: c};
    final balanceHidden = ref.watch(balanceHiddenProvider);
    final displayName = ref.watch(userDisplayNameProvider).valueOrNull;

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
          _GreetingHeader(
            name: displayName,
            email: ref.watch(currentUserProvider)?.email,
          ),
          const SizedBox(height: AppSpacing.xl),
          BalanceCard(
            summary: summary,
            hidden: balanceHidden,
            onToggleHidden: () =>
                ref.read(balanceHiddenProvider.notifier).toggle(),
          ),
          const SizedBox(height: AppSpacing.md),
          SafeToSpendPill(info: budget),
          const SizedBox(height: AppSpacing.xl),
          if (summary.isNewUser)
            const _EmptyState()
          else ...[
            if (topCats.isNotEmpty) ...[
              const _SectionHeader('Top spending'),
              const SizedBox(height: AppSpacing.md),
              TopCategoriesBar(categories: topCats),
              const SizedBox(height: AppSpacing.xl),
            ],
            if (recent.isNotEmpty) ...[
              const _SectionHeader('Recent'),
              const SizedBox(height: AppSpacing.xs),
              for (final TransactionsTableData t in recent)
                RecentTransactionItem(txn: t, category: catById[t.categoryId]),
            ],
          ],
        ],
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({this.name, this.email});

  final String? name;
  final String? email;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final hasName = name != null && name!.trim().isNotEmpty;
    final initial = hasName
        ? name!.trim()[0].toUpperCase()
        : ((email != null && email!.isNotEmpty)
            ? email![0].toUpperCase()
            : 'Z');
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting.toUpperCase(),
                  style: AppTextStyles.microCap.copyWith(
                      color: AppColors.inkMute, letterSpacing: 0.8)),
              const SizedBox(height: 3),
              Text(
                hasName ? '${name!.trim()} 👋' : 'Your money, today',
                style: AppTextStyles.headingSm,
              ),
            ],
          ),
        ),
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primarySubdued,
            shape: BoxShape.circle,
          ),
          child: Text(
            initial,
            style:
                AppTextStyles.amountSm.copyWith(color: AppColors.primaryDeep),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: AppTextStyles.microCap.copyWith(
        color: AppColors.inkSecondary,
        letterSpacing: 0.8,
      ),
    );
  }
}

/// Shown to a brand-new user with no transactions yet.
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
            child: const Icon(Icons.add_chart,
                size: 26, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Add your first transaction',
              style: AppTextStyles.headingSm),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tap the + button below to log income\nor an expense and start tracking.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
          ),
        ],
      ),
    );
  }
}
