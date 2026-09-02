import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firestore/firestore_provider.dart';
import '../data/auth_repository.dart';

part 'auth_provider.g.dart';

/// Provides the [AuthRepository], backed by [FirebaseAuth] + Firestore.
@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository(FirebaseAuth.instance, ref.watch(firestoreProvider));
}

/// Streams Firebase auth changes (sign-in, sign-out, token refresh).
///
/// The router listens to this to drive redirect logic.
@riverpod
Stream<User?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
}

/// The currently signed-in user, or `null`. Recomputes on every auth change.
@riverpod
User? currentUser(Ref ref) {
  // Depend on the auth stream so this invalidates on sign-in/out.
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).currentUser;
}

/// The signed-in user's display name (from the profile doc).
@riverpod
Future<String?> userDisplayName(Ref ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(authRepositoryProvider).fetchDisplayName();
}

/// Whether the signed-in user has finished onboarding.
///
/// Drives the `/onboarding` redirect. Re-fetched whenever auth state changes.
@riverpod
Future<bool> onboardingComplete(Ref ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return false;
  return ref.watch(authRepositoryProvider).isOnboardingComplete();
}
