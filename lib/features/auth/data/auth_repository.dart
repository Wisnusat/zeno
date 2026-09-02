import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/firestore/collection_refs.dart';
import '../../../core/firestore/system_categories.dart';

/// Single access point for all authentication operations.
///
/// Wraps [FirebaseAuth] + the user's `users/{uid}` profile doc. Providers
/// consume this — UI never touches Firebase directly.
class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Currently signed-in user, or `null` if logged out.
  User? get currentUser => _auth.currentUser;

  /// Emits on every auth change (sign-in, sign-out, token refresh).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Doc get _userDoc {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('AuthRepository: no signed-in user');
    }
    return userDoc(_db, uid);
  }

  /// Sign in with email + password. Throws [FirebaseAuthException] on failure.
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    await ensureProfile();
  }

  /// Register a new account. Firebase always creates a session immediately.
  ///
  /// Returns `true` for API parity with the old Supabase flow (which returned
  /// `false` when email confirmation was pending). A courtesy verification
  /// email is sent but not enforced.
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    try {
      await cred.user?.sendEmailVerification();
    } catch (_) {
      // Non-fatal — verification is courtesy only.
    }
    await ensureProfile();
    return true;
  }

  /// Sign out. Local Firestore cache is cleared by the SDK on next sign-in.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// The user's chosen display name from the profile doc, or `null`.
  Future<String?> fetchDisplayName() async {
    if (_auth.currentUser == null) return null;
    final snap = await _userDoc.get();
    return snap.data()?['displayName'] as String?;
  }

  /// Whether the signed-in user has completed onboarding. `false` if no profile
  /// doc exists yet.
  Future<bool> isOnboardingComplete() async {
    if (_auth.currentUser == null) return false;
    final snap = await _userDoc.get();
    return (snap.data()?['onboardingDone'] as bool?) ?? false;
  }

  /// Persist onboarding details and mark onboarding complete.
  Future<void> completeOnboarding({
    required String displayName,
    required int paydayDay,
  }) async {
    await _userDoc.set({
      'displayName': displayName,
      'paydayDay': paydayDay,
      'onboardingDone': true,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  /// Create the `users/{uid}` doc with defaults if missing, then seed the
  /// system categories once. Idempotent — safe to call on every sign-in.
  Future<void> ensureProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final ref = userDoc(_db, uid);
    final snap = await ref.get();
    if (!snap.exists) {
      final now = Timestamp.now();
      await ref.set({
        'displayName': null,
        'paydayDay': 1,
        'dailyFloorIdr': 50000,
        'monthlyIncomeIdr': 0,
        'currencyLocale': 'id_ID',
        'timezone': 'Asia/Jakarta',
        'fcmToken': null,
        'onboardingDone': false,
        'categoriesSeeded': false,
        'createdAt': now,
        'updatedAt': now,
      });
    }
    await _seedSystemCategoriesIfNeeded(uid);
  }

  Future<void> _seedSystemCategoriesIfNeeded(String uid) async {
    final ref = userDoc(_db, uid);
    final snap = await ref.get();
    if ((snap.data()?['categoriesSeeded'] as bool?) ?? false) return;

    final now = Timestamp.now();
    final batch = _db.batch();
    for (var i = 0; i < kSystemCategories.length; i++) {
      final c = kSystemCategories[i];
      batch.set(categoriesRef(_db, uid).doc(c.id), {
        'userId': null,
        'name': c.name,
        'icon': c.icon,
        'colorHex': c.colorHex,
        'monthlyBudgetIdr': null,
        'sortOrder': i,
        'isSystem': true,
        'isDeleted': false,
        'deletedAt': null,
        'createdAt': now,
        'updatedAt': now,
      });
    }
    batch.set(ref, {'categoriesSeeded': true}, SetOptions(merge: true));
    await batch.commit();
  }
}
