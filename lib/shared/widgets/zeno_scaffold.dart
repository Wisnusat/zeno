import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_text_styles.dart';
import '../../features/auth/providers/auth_provider.dart';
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

  void _selectTab(ZenoTab tab) => setState(() => _currentTab = tab);

  void _openRecordSheet() {
    // Stubbed for Phase 2 — real RecordTransactionSheet lands in Phase 4.
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Text('Record transaction — coming in Phase 4'),
      ),
    );
  }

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
                  _TabPlaceholder(
                    eyebrow: 'OVERVIEW',
                    title: 'Home',
                    message: 'Your balance, daily budget and recent\n'
                        'activity will live here.',
                    icon: Icons.home_rounded,
                  ),
                  _TabPlaceholder(
                    eyebrow: 'SPENDING',
                    title: 'Insights',
                    message: 'Category breakdowns and month-over-month\n'
                        'trends are coming next.',
                    icon: Icons.bar_chart_rounded,
                  ),
                  _TabPlaceholder(
                    eyebrow: 'SAVING',
                    title: 'Goals',
                    message: 'Set targets and watch your progress\n'
                        'build over time.',
                    icon: Icons.savings_rounded,
                  ),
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

/// Editorial placeholder for tabs whose real screens arrive in later phases.
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({
    required this.eyebrow,
    required this.title,
    required this.message,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.canvasSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.xl),
            EyebrowTag(label: eyebrow),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTextStyles.displayLg),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
            ),
          ],
        ),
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
