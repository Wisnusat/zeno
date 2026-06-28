import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/widgets/auth_gate.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../shared/widgets/zeno_scaffold.dart';
import '../../shared/widgets/splash_screen.dart';

part 'app_router.g.dart';

/// Central route names. Reference these instead of raw strings at call sites.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const insights = '/insights';
  static const insightsCategory = '/insights/category';
  static const afford = '/afford';
  static const dailyBudget = '/daily-budget';
  static const goals = '/goals';
  static const goalDetail = '/goals/:id';
  static const goalNew = '/goals/new';
  static const transactions = '/transactions';
  static const settings = '/settings';
}

/// The app's [GoRouter], wired to auth state for redirect-based gating.
@riverpod
GoRouter goRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: GoRouterRefreshStream(
      ref.watch(authRepositoryProvider).onAuthStateChange,
    ),
    redirect: (context, state) {
      final isLoggedIn = ref.read(currentUserProvider) != null;
      // onboardingCompleteProvider is async. While it (re)loads — e.g. right
      // after a returning user signs in — its previous value lingers in
      // `valueOrNull`. Treat any loading state as `null` so the gate parks on
      // /splash instead of flashing /onboarding with a stale `false`.
      final asyncOnboarding = ref.read(onboardingCompleteProvider);
      final onboarding =
          asyncOnboarding.isLoading ? null : asyncOnboarding.valueOrNull;

      final gate = AuthGate(
        isLoggedIn: isLoggedIn,
        onboardingComplete: isLoggedIn ? onboarding : false,
      );
      return gate.redirect(state.matchedLocation);
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.home,
        builder: (_, __) => const ZenoScaffold(),
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri}')),
    ),
  );

  // Re-run redirects once the async onboarding status resolves (the auth
  // refresh stream alone won't fire when the future completes).
  ref.listen(onboardingCompleteProvider, (_, __) => router.refresh());

  ref.onDispose(router.dispose);
  return router;
}
