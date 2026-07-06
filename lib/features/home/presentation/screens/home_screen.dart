import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/services/sync_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../insights/presentation/screens/category_detail_screen.dart';
import '../../providers/balance_summary_provider.dart';
import '../../providers/balance_visibility_provider.dart';
import '../../providers/home_data_providers.dart';
import '../../../daily_budget/providers/daily_budget_provider.dart';
import '../../../daily_budget/presentation/screens/daily_budget_screen.dart';
import '../../../afford/presentation/screens/afford_screen.dart';
import '../../../nudges/providers/nudge_providers.dart';
import '../../../nudges/presentation/widgets/nudge_banner.dart';
import '../widgets/balance_card.dart';
import '../widgets/recent_transaction_item.dart';
import '../widgets/safe_to_spend_pill.dart';
import '../widgets/top_categories_bar.dart';
import '../../../../shared/widgets/skeleton.dart';

/// The home dashboard — most-viewed screen. Answers "where am I financially
/// right now?" at a glance: balance, daily safe-to-spend, top spending, and
/// recent activity. All data is read locally from Drift via providers.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openDailyBudget(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const DailyBudgetScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // While the first Drift emit is pending, show a skeleton instead of
    // briefly flashing the empty "new user" state.
    final monthlyAsync = ref.watch(monthlyTransactionsProvider);
    final catsAsync = ref.watch(categoriesProvider);
    if (!monthlyAsync.hasValue || !catsAsync.hasValue) {
      return const _HomeSkeleton();
    }

    final summary = ref.watch(balanceSummaryProvider);
    final budget = ref.watch(dailyBudgetProvider);
    final topCats = ref.watch(topCategoriesProvider);
    final recent =
        ref.watch(recentTransactionsProvider).valueOrNull ?? const [];
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final catById = {for (final c in cats) c.id: c};
    final balanceHidden = ref.watch(balanceHiddenProvider);
    final displayName = ref.watch(userDisplayNameProvider).valueOrNull;
    final lastSynced = ref.watch(lastSyncedAtProvider).valueOrNull;
    final isStale =
        lastSynced != null && DateTime.now().difference(lastSynced).inDays >= 7;
    final nudge = ref.watch(topNudgeProvider);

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
          if (nudge != null) ...[
            NudgeBanner(nudge: nudge),
            const SizedBox(height: AppSpacing.md),
          ],
          if (isStale) ...[
            _StaleBanner(lastSynced: lastSynced),
            const SizedBox(height: AppSpacing.md),
          ],
          _GreetingHeader(
            name: displayName,
            email: ref.watch(currentUserProvider)?.email,
          ),
          const SizedBox(height: AppSpacing.xl),
          BalanceCard(
            summary: summary,
            hidden: balanceHidden,
            onToggleHidden:
                () => ref.read(balanceHiddenProvider.notifier).toggle(),
            onTap: () => _openDailyBudget(context),
          ),
          const SizedBox(height: AppSpacing.md),
          SafeToSpendPill(info: budget, onTap: () => _openDailyBudget(context)),
          const SizedBox(height: AppSpacing.md),
          _AffordButton(
            onTap:
                () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const AffordScreen())),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (summary.isNewUser)
            const _EmptyState()
          else ...[
            if (topCats.isNotEmpty) ...[
              const _SectionHeader('Top spending'),
              const SizedBox(height: AppSpacing.md),
              TopCategoriesBar(
                categories: topCats,
                onTap: (cat) {
                  final now = DateTime.now();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (_) => CategoryDetailScreen(
                            month: DateTime(now.year, now.month),
                            categoryId: cat.id,
                            categoryName: cat.name,
                          ),
                    ),
                  );
                },
              ),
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

/// Banner shown when the app hasn't synced in 7+ days.
class _StaleBanner extends StatelessWidget {
  const _StaleBanner({required this.lastSynced});

  final DateTime lastSynced;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.balanceTightBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 16,
            color: Color(0xFF8A5A12),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Last synced ${lastSynced.timeAgo}. Connect to refresh.',
              style: AppTextStyles.caption.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Entry point to the "Can I afford this?" tool.
class _AffordButton extends StatelessWidget {
  const _AffordButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.help_outline,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text('Can I afford this?', style: AppTextStyles.bodyLg),
              ),
              const Icon(
                Icons.arrow_forward,
                size: 16,
                color: AppColors.inkMute,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shimmer placeholder shown while the dashboard's first data loads.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 90, height: 10, radius: 4),
                    SizedBox(height: AppSpacing.sm),
                    SkeletonBox(width: 160, height: 18, radius: 6),
                  ],
                ),
              ),
              SkeletonBox(width: 40, height: 40, radius: 20),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          const SkeletonBox(height: 188, radius: AppRadius.lg),
          const SizedBox(height: AppSpacing.md),
          const SkeletonBox(height: 60, radius: AppRadius.lg),
          const SizedBox(height: AppSpacing.xl),
          const SkeletonBox(width: 110, height: 10, radius: 4),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < 3; i++) ...[
            Row(
              children: const [
                SkeletonBox(width: 22, height: 22, radius: 6),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: SkeletonBox(height: 12, radius: 4)),
                SizedBox(width: AppSpacing.sm),
                SkeletonBox(width: 64, height: 12, radius: 4),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const SkeletonBox(height: 7, radius: 99),
            const SizedBox(height: AppSpacing.lg),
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
    final initial =
        hasName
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
              Text(
                _greeting.toUpperCase(),
                style: AppTextStyles.microCap.copyWith(
                  color: AppColors.inkMute,
                  letterSpacing: 0.8,
                ),
              ),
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
            style: AppTextStyles.amountSm.copyWith(
              color: AppColors.primaryDeep,
            ),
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
            child: const Icon(
              Icons.add_chart,
              size: 26,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Add your first transaction', style: AppTextStyles.headingSm),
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
