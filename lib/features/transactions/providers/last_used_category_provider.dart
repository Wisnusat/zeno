import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'last_used_category_provider.g.dart';

const _kLastUsedCategoryKey = 'last_used_category_id';

/// Persists the last category used when recording a transaction, so the record
/// sheet can pre-select it across sessions.
@riverpod
class LastUsedCategory extends _$LastUsedCategory {
  @override
  Future<String?> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLastUsedCategoryKey);
  }

  /// Remember [categoryId] as the most recently used category.
  Future<void> set(String categoryId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastUsedCategoryKey, categoryId);
    state = AsyncData(categoryId);
  }
}
