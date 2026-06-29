import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/sync_provider.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/insights/presentation/screens/insights_screen.dart';
import '../../features/transactions/presentation/widgets/record_transaction_sheet.dart';
import 'app_bottom_nav.dart';
import 'eyebrow_tag.dart';

/// The main app shell: bottom nav (5 slots) + center record FAB.
///
/// Holds the four primary tabs in an [IndexedStack] so their state survives tab
/// switches. The center FAB opens the record-transaction sheet (stubbed in
/// Phase 2). A [_NudgeBannerSlot] sits above the tab content (stubbed).
class ZenoScaffold extends ConsumerStatefulWidget {
  const ZenoScaffold({super.key});

  @override
  ConsumerState<ZenoScaffold> createState() => _ZenoScaffoldState();
}

class _ZenoScaffoldState extends ConsumerState<ZenoScaffold> {
  ZenoTab _currentTab = ZenoTab.home;

  static const _tabs = ZenoTab.values;

  @override
  void initState() {
    super.initState();
    // Start offline sync once the user is inside the shell (authenticated).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(syncServiceProvider).start();
    });
  }

  void _selectTab(ZenoTab tab) => setState(() => _currentTab = tab);

  void _openRecordSheet() => RecordTransactionSheet.show(context, ref);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _NudgeBannerSlot(),
            Expanded(
              child: IndexedStack(
                index: _tabs.indexOf(_currentTab),
                children: const [
                  HomeScreen(),
                  InsightsScreen(),
                  GoalsScreen(),
                  _SettingsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openRecordSheet,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: AppBottomNav(
        currentTab: _currentTab,
        onTabSelected: _selectTab,
      ),
    );
  }
}

/// Stubbed slot for the home nudge banner (real widget in Phase 10).
class _NudgeBannerSlot extends StatelessWidget {
  const _NudgeBannerSlot();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Sync status line — all synced / N pending / N conflicts.
class _SyncStatusRow extends ConsumerWidget {
  const _SyncStatusRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingSyncCountProvider).valueOrNull ?? 0;
    final conflicts = ref.watch(conflictCountProvider).valueOrNull ?? 0;

    final (icon, color, label) = conflicts > 0
        ? (Icons.error_outline, AppColors.error,
            '$conflicts ${conflicts == 1 ? "item" : "items"} failed to sync')
        : pending > 0
            ? (Icons.cloud_upload_outlined, AppColors.warning,
                '$pending ${pending == 1 ? "change" : "changes"} pending sync')
            : (Icons.cloud_done_outlined, AppColors.success, 'All synced');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(label, style: AppTextStyles.bodyMd)),
          if (conflicts > 0)
            TextButton(
              onPressed: () => ref.read(syncServiceProvider).clearFailed(),
              child: Text('Clear',
                  style: AppTextStyles.buttonSm
                      .copyWith(color: AppColors.error)),
            )
          else if (pending > 0)
            TextButton(
              onPressed: () => ref.read(syncServiceProvider).flush(),
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}

/// Minimal settings tab — exists in Phase 2 only to verify sign-out works.
/// Replaced by the full settings screen in Phase 11.
class _SettingsTab extends ConsumerWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return SafeArea(
      child: Padding(
        // Extra bottom inset so the destructive button clears the docked FAB.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.huge,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.sm),
            const EyebrowTag(label: 'ACCOUNT'),
            const SizedBox(height: AppSpacing.md),
            Text('Settings', style: AppTextStyles.displayLg),
            const SizedBox(height: AppSpacing.xl),
            if (user?.email != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySubdued,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        user!.email!.substring(0, 1).toUpperCase(),
                        style: AppTextStyles.amountSm
                            .copyWith(color: AppColors.primaryDeep),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Signed in as', style: AppTextStyles.caption),
                          const SizedBox(height: 2),
                          Text(
                            user.email!,
                            style: AppTextStyles.bodyMd,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            const _SyncStatusRow(),
            const Spacer(),
            // Destructive action — kept separate from everything else.
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                icon: const Icon(Icons.logout, size: 18, color: AppColors.error),
                label: Text(
                  'Sign out',
                  style: AppTextStyles.buttonMd.copyWith(color: AppColors.error),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
