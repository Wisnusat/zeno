import 'package:flutter_test/flutter_test.dart';
import 'package:zeno/features/auth/presentation/widgets/auth_gate.dart';

/// The full app can't be pumped in a plain unit test (it needs
/// `Firebase.initializeApp`). Cover the pure redirect gate instead — the piece
/// most likely to regress during backend changes.
void main() {
  group('AuthGate.redirect', () {
    test('logged out -> /login', () {
      const gate = AuthGate(isLoggedIn: false, onboardingComplete: false);
      expect(gate.redirect('/home'), '/login');
      expect(gate.redirect('/login'), isNull);
    });

    test('logged in, onboarding still loading -> /splash', () {
      const gate = AuthGate(isLoggedIn: true, onboardingComplete: null);
      expect(gate.redirect('/home'), '/splash');
      expect(gate.redirect('/splash'), isNull);
    });

    test('logged in, onboarding incomplete -> /onboarding', () {
      const gate = AuthGate(isLoggedIn: true, onboardingComplete: false);
      expect(gate.redirect('/home'), '/onboarding');
      expect(gate.redirect('/onboarding'), isNull);
    });

    test('fully authed bounces away from auth routes, stays on app routes', () {
      const gate = AuthGate(isLoggedIn: true, onboardingComplete: true);
      expect(gate.redirect('/login'), '/home');
      expect(gate.redirect('/home'), isNull);
    });
  });
}
