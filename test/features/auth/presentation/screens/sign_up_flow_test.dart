import 'package:adip_mobile/app/app.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/core/widgets/fw_hero_layout.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/auth/presentation/screens/account_type_screen.dart';
import 'package:adip_mobile/features/auth/presentation/screens/farmer_ready_screen.dart';
import 'package:adip_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:adip_mobile/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:adip_mobile/features/auth/presentation/screens/worker_invite_screen.dart';
import 'package:adip_mobile/features/auth/presentation/screens/worker_pending_screen.dart';
import 'package:adip_mobile/features/farmer_dashboard/presentation/screens/farmer_home_screen.dart';
import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart' show Key, Offset, Scrollable;
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/finders.dart';

void main() {
  late ScriptedAuthRepository repo;
  late MemoryTokenStorage tokens;

  setUp(() {
    repo = ScriptedAuthRepository();
    tokens = MemoryTokenStorage();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: authOverrides(repo, tokens),
        child: const FarmWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// A01 → "Create an account" → A02 → choose role → Continue → A03.
  Future<void> openSignUp(WidgetTester tester, {bool worker = false}) async {
    await scrollAndTap(tester, find.byKey(LoginScreen.createAccountKey));
    expect(find.byType(AccountTypeScreen), findsOneWidget);
    if (worker) await tester.tap(find.text('I am an extension worker'));
    await scrollAndTap(tester, find.byKey(AccountTypeScreen.continueKey));
    expect(find.byType(SignUpScreen), findsOneWidget);
  }

  /// Opens one level's picker and taps an entry.
  Future<void> pick(WidgetTester tester, Key field, String name) async {
    await scrollAndTap(tester, find.byKey(field));
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String password = 'strong-pass-1',
  }) async {
    await tester.enterText(find.byKey(SignUpScreen.nameKey), 'Almaz Bekele');
    await tester.enterText(find.byKey(SignUpScreen.phoneKey), '911223344');
    await pick(tester, SignUpScreen.regionKey, 'Oromia');
    await pick(tester, SignUpScreen.zoneKey, 'East Shewa');
    await pick(tester, SignUpScreen.woredaKey, 'Dugda');
    await scrollAndEnter(
      tester,
      find.byKey(SignUpScreen.passwordKey),
      password,
    );
  }

  Future<void> submit(WidgetTester tester) =>
      scrollAndTap(tester, find.byKey(SignUpScreen.submitKey));

  /// Worker: details → Continue → step 3 → enter [code] → Submit for approval.
  Future<void> submitInvite(WidgetTester tester, String code) async {
    await submit(tester);
    expect(find.byType(WorkerInviteScreen), findsOneWidget);
    await tester.enterText(find.byKey(WorkerInviteScreen.codeKey), code);
    await tester.pump();
    await scrollAndTap(tester, find.byKey(WorkerInviteScreen.submitKey));
  }

  testWidgets('farmer: A02 → A03 → A04 → Go to home lands on the farmer home', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSignUp(tester);
    expect(find.text('Farmer account'), findsOneWidget);

    await fillForm(tester);
    await submit(tester);

    expect(repo.lastSignUpRole, 'farmer');
    expect(repo.lastSignUp?.woredaId, '00000000-0000-4000-8000-000000000012');
    expect(repo.lastSignUp?.inviteCode, isNull);
    expect(repo.lastSignUp?.phone, '+251911223344');
    expect(find.byType(FarmerReadyScreen), findsOneWidget);
    expect(await tokens.readToken(), 'new-farmer-token');

    await scrollAndTap(tester, find.byKey(FarmerReadyScreen.goHomeKey));
    expect(find.byType(FarmerHomeScreen), findsOneWidget);
  });

  testWidgets('worker: submit for approval shows A05 and stays signed out', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSignUp(tester, worker: true);
    expect(find.text('Extension worker account'), findsOneWidget);

    await fillForm(tester);
    await submitInvite(tester, 'k7qm-3xpa');

    expect(repo.lastSignUpRole, 'extension_worker');
    expect(repo.lastSignUp?.inviteCode, 'K7QM-3XPA');
    expect(find.byType(WorkerPendingScreen), findsOneWidget);
    expect(await tokens.readToken(), isNull);

    await scrollAndTap(tester, find.text('Back to sign in'));
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a short password and missing woreda are caught before sending', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSignUp(tester);

    await tester.enterText(find.byKey(SignUpScreen.nameKey), 'Almaz');
    await tester.enterText(find.byKey(SignUpScreen.phoneKey), '911223344');
    await scrollAndEnter(tester, find.byKey(SignUpScreen.passwordKey), 'short');
    await submit(tester);

    expect(find.text('Choose your woreda.'), findsOneWidget);
    // The helper and the error share the same words; the error replaces the helper.
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(repo.lastSignUp, isNull);
  });

  testWidgets(
    'a phone that is already registered is shown on the phone field',
    (tester) async {
      repo.registerFailure = const AppFailure(
        FailureKind.conflict,
        code: 'PHONE_TAKEN',
      );
      await pumpApp(tester);
      await openSignUp(tester);
      await fillForm(tester);
      await submit(tester);

      expect(
        find.text(
          'An account with this phone number already exists. Sign in instead.',
        ),
        findsOneWidget,
      );
      expect(find.byType(SignUpScreen), findsOneWidget);
    },
  );

  testWidgets('a pending worker who signs in sees the approval message', (
    tester,
  ) async {
    repo.loginFailure = const AppFailure(
      FailureKind.forbidden,
      code: 'ACCOUNT_PENDING_APPROVAL',
    );
    await pumpApp(tester);

    await tester.enterText(find.byKey(LoginScreen.phoneFieldKey), '922334455');
    await tester.enterText(
      find.byKey(LoginScreen.passwordFieldKey),
      'pw-12345',
    );
    await tester.tap(find.byKey(LoginScreen.submitKey));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Your account is waiting for approval. You can sign in once your office approves it.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'zone and woreda unlock in order and reset when a parent changes',
    (tester) async {
      await pumpApp(tester);
      await openSignUp(tester);

      // Zone is locked until a region is chosen.
      await scrollAndTap(tester, find.byKey(SignUpScreen.zoneKey));
      expect(find.text('East Shewa'), findsNothing);

      await pick(tester, SignUpScreen.regionKey, 'Oromia');
      await pick(tester, SignUpScreen.zoneKey, 'East Shewa');
      await pick(tester, SignUpScreen.woredaKey, "Ada'a");
      expect(find.text("Ada'a"), findsOneWidget);

      // Switching region clears zone and woreda.
      await pick(tester, SignUpScreen.regionKey, 'Amhara');
      expect(find.text("Ada'a"), findsNothing);
      expect(find.text('Choose your zone'), findsOneWidget);
      expect(find.text('Choose your woreda'), findsOneWidget);

      await pick(tester, SignUpScreen.zoneKey, 'South Wello');
      await pick(tester, SignUpScreen.woredaKey, 'Argoba');
      expect(find.text('Argoba'), findsOneWidget);
    },
  );

  testWidgets('a refused invite code is shown on the invite code field', (
    tester,
  ) async {
    repo.registerFailure = const AppFailure(
      FailureKind.validation,
      code: 'VALIDATION_ERROR',
      fieldErrors: {
        'inviteCode': ['This invite code is not valid.'],
      },
    );
    await pumpApp(tester);
    await openSignUp(tester, worker: true);
    await fillForm(tester);
    await submitInvite(tester, 'ZZZZZZZZ');

    expect(
      find.text(
        'This invite code is not valid. Check it, or ask your office for a new one.',
      ),
      findsOneWidget,
    );
    expect(find.byType(WorkerInviteScreen), findsOneWidget);
  });

  testWidgets('worker: Back from the code step keeps the details', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSignUp(tester, worker: true);
    await fillForm(tester);
    await submit(tester);
    expect(find.byType(WorkerInviteScreen), findsOneWidget);

    await scrollAndTap(tester, find.byTooltip('Back'));

    expect(find.byType(SignUpScreen), findsOneWidget);
    expect(find.text('Almaz Bekele'), findsOneWidget);
    expect(find.text('911 223 344'), findsOneWidget);
    await scrollTo(tester, find.text('Dugda'));
    expect(find.text('Oromia'), findsOneWidget);
    expect(find.text('East Shewa'), findsOneWidget);
  });

  testWidgets('worker: an incomplete code is caught before sending', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSignUp(tester, worker: true);
    await fillForm(tester);
    await submitInvite(tester, 'K7QM');

    expect(
      find.text('Enter all 8 characters of your invite code.'),
      findsOneWidget,
    );
    expect(repo.lastSignUp, isNull);
  });

  testWidgets('phone field accepts only +2519/+2517 numbers', (tester) async {
    await pumpApp(tester);
    await openSignUp(tester);
    await tester.enterText(find.byKey(SignUpScreen.phoneKey), '8112345678');
    await tester.pump();
    expect(find.text('+251'), findsOneWidget);
    expect(find.text('811 234 567'), findsNothing);
  });

  testWidgets('sign-up: the photo and button stay put; only the form scrolls', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSignUp(tester);

    final photo = find.byType(FwHeroImage);
    final button = find.byKey(SignUpScreen.submitKey);
    final name = find.byKey(SignUpScreen.nameKey);
    final photoBefore = tester.getTopLeft(photo);
    final buttonBefore = tester.getTopLeft(button);
    final nameBefore = tester.getTopLeft(name);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(photo), photoBefore);
    expect(tester.getTopLeft(button), buttonBefore);
    expect(tester.getTopLeft(name).dy, lessThan(nameBefore.dy));
  });
}
