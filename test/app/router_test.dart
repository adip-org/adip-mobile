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
