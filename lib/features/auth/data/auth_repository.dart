import 'package:supabase_flutter/supabase_flutter.dart';

/// Single access point for all authentication operations.
///
/// Wraps the Supabase Auth client. Providers consume this — UI never touches
/// Supabase directly (see code structure doc §3).
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  /// Currently signed-in user, or `null` if logged out.
  User? get currentUser => _client.auth.currentUser;

  /// Emits on every auth change (sign-in, sign-out, token refresh).
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  /// Sign in with email + password. Throws [AuthException] on failure.
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  /// Register a new account. The `handle_new_user()` trigger creates the
  /// matching `user_profiles` row server-side.
  ///
  /// Returns `true` if a session was created (auto sign-in — email confirmation
  /// disabled) or `false` if the account needs email verification before the
  /// user can sign in (`session` is null until confirmed).
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    final res = await _client.auth.signUp(email: email, password: password);
    return res.session != null;
  }

  /// Sign out. Local Drift data is preserved (per feature spec §Authentication).
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// The user's chosen display name from `user_profiles`, or `null`.
  Future<String?> fetchDisplayName() async {
    final user = currentUser;
    if (user == null) return null;
    final row = await _client
        .from('user_profiles')
        .select('display_name')
        .eq('id', user.id)
        .maybeSingle();
    return row?['display_name'] as String?;
  }

  /// Whether the signed-in user has completed onboarding.
  ///
  /// Reads `user_profiles.onboarding_done` for the current user. Returns
  /// `false` if no row exists yet (profile still being created by trigger).
  Future<bool> isOnboardingComplete() async {
    final user = currentUser;
    if (user == null) return false;

    final row = await _client
        .from('user_profiles')
        .select('onboarding_done')
        .eq('id', user.id)
        .maybeSingle();

    return row?['onboarding_done'] as bool? ?? false;
  }

  /// Persist onboarding details and mark onboarding complete.
  Future<void> completeOnboarding({
    required String displayName,
    required int paydayDay,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw StateError('completeOnboarding called with no signed-in user');
    }

    await _client.from('user_profiles').update({
      'display_name': displayName,
      'payday_day': paydayDay,
      'onboarding_done': true,
    }).eq('id', user.id);
  }
}
