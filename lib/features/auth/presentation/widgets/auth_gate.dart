import 'dart:async';
import 'package:flutter/foundation.dart';

/// Bridges a Riverpod stream into a [Listenable] for go_router's
/// `refreshListenable`. The router re-evaluates its redirect every time the
/// wrapped stream emits (i.e. on any auth state change).
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (_) => notifyListeners(),
        );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Pure redirect decision for the router.
///
/// Centralizes the auth + onboarding gate so the rule lives in one place:
/// - logged out → `/login`
/// - logged in, onboarding incomplete → `/onboarding`
/// - logged in, onboarding loading → `/splash`
/// - logged in & onboarded but sitting on an auth route → `/home`
class AuthGate {
  const AuthGate({
    required this.isLoggedIn,
    required this.onboardingComplete,
  });

  final bool isLoggedIn;

  /// `null` while the onboarding status is still loading.
  final bool? onboardingComplete;

  static const splash = '/splash';
  static const login = '/login';
  static const onboarding = '/onboarding';
  static const home = '/home';

  static const _authRoutes = {splash, login, onboarding};

  /// Returns the path to redirect to, or `null` to stay put.
  String? redirect(String location) {
    if (!isLoggedIn) {
      return location == login ? null : login;
    }

    // Logged in but onboarding status not resolved yet.
    if (onboardingComplete == null) {
      return location == splash ? null : splash;
    }

    if (onboardingComplete == false) {
      return location == onboarding ? null : onboarding;
    }

    // Fully authed — bounce away from auth-only routes.
    if (_authRoutes.contains(location)) return home;
    return null;
  }
}
