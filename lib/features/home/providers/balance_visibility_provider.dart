import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'balance_visibility_provider.g.dart';

const _kBalanceHiddenKey = 'balance_hidden';

/// Whether the balance amounts are masked (`Rp ••••`). Persisted across sessions.
@riverpod
class BalanceHidden extends _$BalanceHidden {
  @override
  bool build() {
    // Default visible; hydrate the persisted value asynchronously.
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_kBalanceHiddenKey) ?? false;
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kBalanceHiddenKey, next);
  }
}
