import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/account/data/models/account_profile.dart';
import 'package:adip_mobile/features/account/data/repositories/fake_account_repository.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:adip_mobile/features/account/presentation/screens/account_screen.dart';
import 'package:adip_mobile/features/account/presentation/widgets/account_header.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/account_harness.dart';
import '../../../../helpers/fake_auth.dart';

void main() {
  testWidgets('F06 shows a spinner, then the farmer profile and settings', (
    tester,
  ) async {
    final h = AccountHarness();
    await h.pump(tester);
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Account'), findsWidgets);
    expect(find.text('DA'), findsOneWidget); // initials avatar
    expect(find.text('Demo Farmer A'), findsNWidgets(2)); // header + row
    expect(find.text('Farmer'), findsOneWidget);
    expect(find.byKey(AccountHeader.editKey), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('+251 900 000 001'), findsOneWidget);
    expect(find.text('Woreda'), findsOneWidget);
    expect(find.text("Ada'a"), findsOneWidget);
    expect(find.text('Region'), findsOneWidget);
    expect(find.text('Oromia'), findsOneWidget);
    expect(find.text('Zone'), findsOneWidget);
    expect(find.text('East Shewa'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Change password'), findsOneWidget);
    expect(find.byKey(AccountScreen.signOutKey), findsOneWidget);
  });

  testWidgets('E05 shows the staff ID and the office-assigned woreda', (
    tester,
  ) async {
    final h = AccountHarness(user: expertA);
    await h.pump(tester);
    await tester.pumpAndSettle();

    expect(find.text('Extension worker'), findsOneWidget);
    expect(find.text('Staff ID'), findsOneWidget);
    expect(find.text('EW-DEMO-0003'), findsOneWidget);
    expect(find.text('Assigned woreda (set by your office)'), findsOneWidget);
    expect(find.text('Full name'), findsNothing);
    expect(find.text('Review'), findsOneWidget); // expert bottom nav
  });

  testWidgets('E05 says when the office has not set a staff ID yet', (
    tester,
  ) async {
    final h = AccountHarness(
      user: expertA,
      account: FakeAccountRepository(
        profile: const AccountProfile(
          id: '00000000-0000-4000-8000-000000000003',
          role: UserRole.extensionWorker,
          fullName: 'Demo Expert A',
          phone: '+251900000003',
          staffId: null,
          woredas: [FakeAccountRepository.woredaA],
        ),
        delay: Duration.zero,
      ),
    );
    await h.pump(tester);
    await tester.pumpAndSettle();

    expect(find.text('Not set yet'), findsOneWidget);
  });

  testWidgets('error shows Retry, which loads the profile again', (
    tester,
  ) async {
    final h = AccountHarness();
    h.account.failWith = const AppFailure.unavailable();
    await h.pump(tester);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load your account"), findsOneWidget);
    // Settings and sign-out stay usable while offline.
    expect(find.byKey(AccountScreen.signOutKey), findsOneWidget);
    expect(find.byKey(AccountHeader.editKey), findsNothing);

    final callsBefore = h.account.profileCalls;
    h.account.failWith = null;
    await AccountHarness.tap(tester, find.text('Retry'));

    expect(h.account.profileCalls, callsBefore + 1);
    expect(find.text("Ada'a"), findsOneWidget);
  });

  testWidgets(
    'F06-signout: Stay signed in keeps the session; Sign out ends it',
    (tester) async {
      final h = AccountHarness();
      await h.pump(tester);
      await tester.pumpAndSettle();

      await AccountHarness.tap(tester, find.byKey(AccountScreen.signOutKey));
      expect(find.text('Sign out?'), findsOneWidget);
      await AccountHarness.tap(tester, find.text('Stay signed in'));
      expect(h.container.read(sessionProvider), isA<Authenticated>());

      await AccountHarness.tap(tester, find.byKey(AccountScreen.signOutKey));
      await AccountHarness.tap(
        tester,
        find.widgetWithText(FilledButton, 'Sign out'),
      );
      expect(h.container.read(sessionProvider), isA<SignedOut>());
      expect(h.auth.logoutCalls, 1);
    },
  );

  testWidgets('the farmer nav goes to the other tabs', (tester) async {
    final h = AccountHarness();
    await h.pump(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cases'));
    await tester.pumpAndSettle();
    expect(find.text('route:/cases'), findsOneWidget);
  });

  testWidgets('the expert nav goes to Reports', (tester) async {
    final h = AccountHarness(user: expertA);
    await h.pump(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('route:/expert/reports'), findsOneWidget);
  });

  testWidgets('works at 360dp wide and 200% text size', (tester) async {
    final h = AccountHarness(user: expertA);
    await h.pump(tester);
    tester.view.physicalSize = const Size(360, 780);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(AccountScreen.signOutKey));
    expect(find.byKey(AccountScreen.signOutKey), findsOneWidget);
  });
}
