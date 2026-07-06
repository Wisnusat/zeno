import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../home/providers/home_data_providers.dart';
import '../../settings/providers/user_profile_provider.dart';

part 'recurring_templates_provider.g.dart';

/// Active recurring templates for the signed-in user.
@riverpod
Stream<List<RecurringTemplatesTableData>> recurringTemplates(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(transactionRepositoryProvider).watchActiveTemplates(userId);
}

const _kRecurringPromptMonthKey = 'recurring_prompt_month';

/// Decides whether to show the payday recurring-confirm sheet.
///
/// Prompts once per month, on or after the user's payday, when active templates
/// exist and we haven't already prompted this month.
@riverpod
class RecurringPrompt extends _$RecurringPrompt {
  @override
  bool build() => false;

  /// Returns true if the confirm sheet should be shown now.
  Future<bool> shouldPrompt() async {
    final templates = ref.read(recurringTemplatesProvider).valueOrNull ?? const [];
    if (templates.isEmpty) return false;

    final profile = ref.read(userProfileProvider).valueOrNull;
    final payday = profile?.paydayDay ?? 1;
    final now = DateTime.now();
    if (now.day < payday) return false;

    final prefs = await SharedPreferences.getInstance();
    final key = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    if (prefs.getString(_kRecurringPromptMonthKey) == key) return false;
    return true;
  }

  /// Record that we've prompted for the current month (so we don't re-prompt).
  Future<void> markPrompted() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final key = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    await prefs.setString(_kRecurringPromptMonthKey, key);
  }
}
