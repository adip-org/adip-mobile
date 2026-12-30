import 'dart:ui' show Size;

import 'package:adip_mobile/app/app.dart';
import 'package:adip_mobile/app/router.dart';
import 'package:adip_mobile/core/storage/onboarding_store.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/auth/presentation/screens/account_type_screen.dart';
import 'package:adip_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:adip_mobile/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:adip_mobile/features/farmer_dashboard/presentation/screens/farmer_home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  late ScriptedAuthRepository repo;
  late MemoryTokenStorage tokens;
  late MemoryOnboardingStore onboarding;

  setUp(() {
    repo = ScriptedAuthRepository();
    tokens = MemoryTokenStorage();
    onboarding = MemoryOnboardingStore();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: authOverrides(repo, tokens, onboarding: onboarding),
        child: const FarmWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  testWidgets('first launch: O1 → Next → O2 → Next → O3', (tester) async {
    await pumpApp(tester);

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Show us what is wrong with your crop'), findsOneWidget);

    await tapKey(tester, OnboardingScreen.nextKey);
    expect(find.text('Get an early answer'), findsOneWidget);
    // The AI card is an illustration, never an invented diagnosis.
    expect(find.text('Example result'), findsOneWidget);

    await tapKey(tester, OnboardingScreen.nextKey);
    expect(find.text('Hear from an expert near you'), findsOneWidget);
    expect(find.byKey(OnboardingScreen.skipKey), findsNothing);
  });

  testWidgets('Skip goes straight to sign-in and remembers onboarding', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapKey(tester, OnboardingScreen.skipKey);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(onboarding.seen, isTrue);
  });

  testWidgets('Skip on O2 also goes to sign-in', (tester) async {
    await pumpApp(tester);
    await tapKey(tester, OnboardingScreen.nextKey);
    await tapKey(tester, OnboardingScreen.skipKey);

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('O3 Create an account → A02, and onboarding is remembered', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapKey(tester, OnboardingScreen.nextKey);
    await tapKey(tester, OnboardingScreen.nextKey);
    await tapKey(tester, OnboardingScreen.createAccountKey);

    expect(find.byType(AccountTypeScreen), findsOneWidget);
    expect(onboarding.seen, isTrue);
  });

  testWidgets('O3 I already have an account → A01', (tester) async {
    await pumpApp(tester);
    await tapKey(tester, OnboardingScreen.nextKey);
    await tapKey(tester, OnboardingScreen.nextKey);
    await tapKey(tester, OnboardingScreen.haveAccountKey);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(onboarding.seen, isTrue);
  });

  testWidgets('a device that has seen onboarding goes straight to sign-in', (
    tester,
  ) async {
    onboarding.seen = true;
    await pumpApp(tester);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a signed-in user never sees onboarding', (tester) async {
    await tokens.save(
      token: 't',
      expiresAt: fixedNow.add(const Duration(minutes: 30)),
    );
    await pumpApp(tester);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(FarmerHomeScreen), findsOneWidget);
  });

  test('router: a first-run device is held on onboarding', () {
    const firstRun = SignedOut(firstRun: true);
    expect(redirectFor(firstRun, Routes.login), Routes.onboarding);
    expect(redirectFor(firstRun, Routes.register), Routes.onboarding);
    expect(redirectFor(firstRun, Routes.onboarding), isNull);
    expect(redirectFor(const SignedOut(), Routes.onboarding), Routes.login);
  });
}
