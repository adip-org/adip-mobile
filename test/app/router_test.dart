import 'package:adip_mobile/app/router.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth.dart';

void main() {
  group('redirectFor', () {
    test(
      'while checking the session everything goes to the startup screen',
      () {
        expect(
          redirectFor(const SessionInitializing(), Routes.login),
          Routes.startup,
        );
        expect(
          redirectFor(const SessionCheckFailed(), Routes.farmerHome),
          Routes.startup,
        );
        expect(
          redirectFor(const SessionInitializing(), Routes.startup),
          isNull,
        );
      },
    );

    test(
      'first launch routes to language picker, then onboarding, then login',
      () {
        const needsLang = SignedOut(needsLanguage: true, firstRun: true);
        expect(redirectFor(needsLang, Routes.startup), Routes.language);
        expect(redirectFor(needsLang, Routes.onboarding), Routes.language);
        expect(redirectFor(needsLang, Routes.login), Routes.language);
        expect(redirectFor(needsLang, Routes.language), isNull);

        const firstRun = SignedOut(firstRun: true);
        expect(redirectFor(firstRun, Routes.language), Routes.onboarding);
        expect(redirectFor(firstRun, Routes.login), Routes.onboarding);
        expect(redirectFor(firstRun, Routes.onboarding), isNull);

        const ready = SignedOut();
        expect(redirectFor(ready, Routes.language), Routes.login);
        expect(redirectFor(ready, Routes.onboarding), Routes.login);
        expect(redirectFor(ready, Routes.login), isNull);
      },
    );

    test('signed out users can only see the login screen', () {
      expect(redirectFor(const SignedOut(), Routes.farmerHome), Routes.login);
      expect(redirectFor(const SignedOut(), Routes.expertHome), Routes.login);
      expect(redirectFor(const SignedOut(expired: true), Routes.login), isNull);
    });

    test('after sign-in the server role picks the home', () {
      expect(
        redirectFor(const Authenticated(farmerA), Routes.login),
        Routes.farmerHome,
      );
      expect(
        redirectFor(const Authenticated(expertA), Routes.startup),
        Routes.expertHome,
      );
    });

    test(
      'a farmer cannot open expert routes and an expert cannot open farmer routes',
      () {
        expect(
          redirectFor(const Authenticated(farmerA), '/expert/referrals'),
          Routes.farmerHome,
        );
        expect(
          redirectFor(const Authenticated(farmerA), Routes.expertReports),
          Routes.farmerHome,
        );
        expect(
          redirectFor(const Authenticated(expertA), Routes.expertReports),
          isNull,
        );
        expect(
          redirectFor(const Authenticated(expertA), '/cases/abc'),
          Routes.expertHome,
        );
        expect(
          redirectFor(const Authenticated(expertA), '/notifications'),
          Routes.expertHome,
        );
        expect(redirectFor(const Authenticated(farmerA), '/cases/abc'), isNull);
      },
    );

    test('each role opens only its own account screen (F06 / E05)', () {
      expect(redirectFor(const Authenticated(farmerA), Routes.account), isNull);
      expect(
        redirectFor(const Authenticated(farmerA), Routes.expertAccount),
        Routes.farmerHome,
      );
      expect(
        redirectFor(const Authenticated(expertA), Routes.expertAccount),
        isNull,
      );
      expect(
        redirectFor(const Authenticated(expertA), Routes.account),
        Routes.expertHome,
      );
      expect(redirectFor(const SignedOut(), Routes.account), Routes.login);
    });

    test('signed out users may use sign-up; signed in users are sent home', () {
      expect(redirectFor(const SignedOut(), Routes.register), isNull);
      expect(redirectFor(const SignedOut(), Routes.registerWorker), isNull);
      expect(redirectFor(const SignedOut(), Routes.registerPending), isNull);
      expect(redirectFor(const SignedOut(), Routes.welcome), Routes.login);
      expect(
        redirectFor(const Authenticated(farmerA), Routes.registerFarmer),
        Routes.farmerHome,
      );
    });

    test('a just-registered farmer sees A04 first, then home', () {
      const fresh = Authenticated(farmerA, welcome: true);
      expect(redirectFor(fresh, Routes.registerFarmer), Routes.welcome);
      expect(redirectFor(fresh, Routes.farmerHome), Routes.welcome);
      expect(redirectFor(fresh, Routes.welcome), isNull);
      expect(
        redirectFor(const Authenticated(farmerA), Routes.welcome),
        Routes.farmerHome,
      );
    });
  });
}
