import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/sync_provider.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/insights/presentation/screens/insights_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/transactions/presentation/widgets/record_transaction_sheet.dart';
import '../../features/transactions/presentation/widgets/recurring_confirm_sheet.dart';
import '../../features/transactions/providers/recurring_templates_provider.dart';
import 'app_bottom_nav.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Start offline sync once the user is inside the shell (authenticated).
      ref.read(syncServiceProvider).start();
      // Prompt for recurring items if it's payday and we haven't this month.
      // Wait for the templates stream's first emission before deciding.
      final templates = await ref.read(recurringTemplatesProvider.future);
      if (templates.isEmpty) return;
      final shouldPrompt =
          await ref.read(recurringPromptProvider.notifier).shouldPrompt();
      if (!mounted || !shouldPrompt) return;
      RecurringConfirmSheet.show(context, templates);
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
                  SettingsScreen(),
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
