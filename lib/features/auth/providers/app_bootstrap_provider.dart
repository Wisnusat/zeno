import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'auth_provider.dart';

part 'app_bootstrap_provider.g.dart';

/// Fire-and-forget bootstrap: whenever a user is signed in, make sure their
/// `users/{uid}` profile doc exists and the system categories are seeded.
///
/// `signInWithEmail` / `signUp` already call `ensureProfile()`, but this covers
/// a returning user who was already signed in at cold start (or a prior attempt
/// that failed mid-way). Watch it once high in the widget tree.
@Riverpod(keepAlive: true)
Future<void> appBootstrap(Ref ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return;
  await ref.read(authRepositoryProvider).ensureProfile();
}
