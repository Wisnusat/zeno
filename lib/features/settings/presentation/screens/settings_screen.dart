import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/extensions/int_extensions.dart';
import '../../../../core/services/sync_provider.dart';
import '../../../../core/utils/thousands_input_formatter.dart';
import '../../../../shared/widgets/eyebrow_tag.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../home/providers/home_data_providers.dart';
import '../../providers/user_profile_provider.dart';

/// Full settings screen — profile, budget thresholds, sync status, sign out.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _editText({
    required BuildContext context,
    required WidgetRef ref,
    required String userId,
    required String title,
    required String current,
  }) async {
    final controller = TextEditingController(text: current);
    final value = await showDialog<String>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Your name'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
    if (value != null && value.isNotEmpty) {
      await ref
          .read(userRepositoryProvider)
          .updateProfile(userId: userId, displayName: value);
    }
  }

  Future<void> _editAmount({
    required BuildContext context,
    required WidgetRef ref,
    required String userId,
    required String title,
    required int current,
    required bool isFloor,
  }) async {
    final controller = TextEditingController(
      text: current > 0 ? current.toString() : '',
    );
    final value = await showDialog<int>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                ThousandsInputFormatter(maxValue: AppConstants.maxAmountIdr),
              ],
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed:
                    () => Navigator.pop(
                      ctx,
                      int.tryParse(
                            controller.text.replaceAll(RegExp(r'[^0-9]'), ''),
                          ) ??
                          0,
                    ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
    if (value == null) return;
    await ref
        .read(userRepositoryProvider)
        .updateProfile(
          userId: userId,
          dailyFloorIdr: isFloor ? value : null,
          monthlyIncomeIdr: isFloor ? null : value,
        );
  }

  Future<void> _editPayday({
    required BuildContext context,
    required WidgetRef ref,
    required String userId,
    required int current,
  }) async {
    var selected = current;
    final value = await showDialog<int>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Payday'),
            content: StatefulBuilder(
              builder:
                  (ctx, setLocal) => DropdownButton<int>(
                    value: selected,
                    isExpanded: true,
                    items: [
                      for (var d = 1; d <= 31; d++)
                        DropdownMenuItem(value: d, child: Text('Day $d')),
                    ],
                    onChanged: (v) => setLocal(() => selected = v ?? selected),
                  ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, selected),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
    if (value != null) {
      await ref
          .read(userRepositoryProvider)
          .updateProfile(userId: userId, paydayDay: value);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final userId = ref.watch(currentUserIdProvider);

    final name =
        (profile?.displayName?.trim().isNotEmpty ?? false)
            ? profile!.displayName!.trim()
            : '—';
    final payday = profile?.paydayDay ?? 1;
    final floor = profile?.dailyFloorIdr ?? AppConstants.defaultDailyFloor;
    final income = profile?.monthlyIncomeIdr ?? 0;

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
          const EyebrowTag(label: 'ACCOUNT'),
          const SizedBox(height: AppSpacing.md),
          Text('Settings', style: AppTextStyles.displayLg),
          const SizedBox(height: AppSpacing.xl),
          if (user?.email != null) _AccountCard(email: user!.email!),
          const SizedBox(height: AppSpacing.xl),
          const _SectionLabel('Profile'),
          _SettingRow(
            label: 'Name',
            value: name,
            onTap:
                userId == null
                    ? null
                    : () => _editText(
                      context: context,
                      ref: ref,
                      userId: userId,
                      title: 'Your name',
                      current: name == '—' ? '' : name,
                    ),
          ),
          _SettingRow(
            label: 'Payday',
            value: 'Day $payday',
            onTap:
                userId == null
                    ? null
                    : () => _editPayday(
                      context: context,
                      ref: ref,
                      userId: userId,
                      current: payday,
                    ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _SectionLabel('Budget'),
          _SettingRow(
            label: 'Daily floor',
            value: floor.displayIDR,
            helper: "Days below this are flagged 'tight'.",
            onTap:
                userId == null
                    ? null
                    : () => _editAmount(
                      context: context,
                      ref: ref,
                      userId: userId,
                      title: 'Daily floor',
                      current: floor,
                      isFloor: true,
                    ),
          ),
          _SettingRow(
            label: 'Monthly income',
            value: income > 0 ? income.displayIDR : 'Not set',
            helper: 'Used before you log income this month.',
            onTap:
                userId == null
                    ? null
                    : () => _editAmount(
                      context: context,
                      ref: ref,
                      userId: userId,
                      title: 'Monthly income',
                      current: income,
                      isFloor: false,
                    ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _SectionLabel('Sync'),
          const _SyncStatusCard(),
          const SizedBox(height: AppSpacing.xxl),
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
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.email});
  final String email;

  @override
  Widget build(BuildContext context) {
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
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primarySubdued,
              shape: BoxShape.circle,
            ),
            child: Text(
              email.substring(0, 1).toUpperCase(),
              style: AppTextStyles.amountSm.copyWith(
                color: AppColors.primaryDeep,
              ),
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
                  email,
                  style: AppTextStyles.bodyMd,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.microCap.copyWith(
          color: AppColors.inkSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.value,
    this.helper,
    this.onTap,
  });

  final String label;
  final String value;
  final String? helper;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.bodyLg),
                    if (helper != null) ...[
                      const SizedBox(height: 2),
                      Text(helper!, style: AppTextStyles.caption),
                    ],
                  ],
                ),
              ),
              Text(
                value,
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMute),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.inkMute,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncStatusCard extends ConsumerWidget {
  const _SyncStatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingSyncCountProvider).valueOrNull ?? 0;
    final conflicts = ref.watch(conflictCountProvider).valueOrNull ?? 0;
    final lastSynced = ref.watch(lastSyncedAtProvider).valueOrNull;

    final (icon, color, label) =
        conflicts > 0
            ? (
              Icons.error_outline,
              AppColors.error,
              '$conflicts ${conflicts == 1 ? "item" : "items"} failed to sync',
            )
            : pending > 0
            ? (
              Icons.cloud_upload_outlined,
              AppColors.warning,
              '$pending ${pending == 1 ? "change" : "changes"} pending',
            )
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodyMd),
                if (lastSynced != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Last synced ${lastSynced.timeAgo}',
                    style: AppTextStyles.caption,
                  ),
                ],
              ],
            ),
          ),
          if (conflicts > 0)
            TextButton(
              onPressed: () => ref.read(syncServiceProvider).clearFailed(),
              child: Text(
                'Clear',
                style: AppTextStyles.buttonSm.copyWith(color: AppColors.error),
              ),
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
