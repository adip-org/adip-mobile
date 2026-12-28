import 'package:adip_mobile/features/account/presentation/screens/account_screen.dart';
import 'package:adip_mobile/app/app.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:adip_mobile/features/expert_dashboard/presentation/screens/expert_home_screen.dart';
import 'package:adip_mobile/features/farmer_dashboard/presentation/screens/farmer_home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show FilledButton;

import '../../../../helpers/fake_auth.dart';

void main() {
  late ScriptedAuthRepository repo;
  late MemoryTokenStorage tokens;

  setUp(() {
    repo = ScriptedAuthRepository();
    tokens = MemoryTokenStorage();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: authOverrides(repo, tokens),
        child: const FarmWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> signIn(
    WidgetTester tester, {
    String phone = '900000001',
    String pw = 'pw',
  }) async {
    await tester.enterText(find.byKey(LoginScreen.phoneFieldKey), phone);
    await tester.enterText(find.byKey(LoginScreen.passwordFieldKey), pw);
    await tester.tap(find.byKey(LoginScreen.submitKey));
    await tester.pumpAndSettle();
  }

  testWidgets('A01 shows sign-in copy and the Create an account link', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Sign in'), findsWidgets);
    expect(
      find.text('Use your assigned phone number and password.'),
      findsOneWidget,
    );
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('empty fields show inline errors and do not call the server', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(LoginScreen.submitKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter your phone number.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(repo.loginCalls, 0);
  });

  testWidgets(
    'A01-error: wrong credentials show the generic message and clear the password',
    (tester) async {
      repo.loginFailure = const AppFailure(
        FailureKind.unauthorized,
        code: 'INVALID_CREDENTIALS',
      );
      await pumpApp(tester);

      await signIn(tester, pw: 'wrong');

      expect(
        find.text('Phone number or password is incorrect.'),
        findsOneWidget,
      );
      expect(find.text('900 000 001'), findsOneWidget);
      expect(find.text('wrong'), findsNothing);
    },
  );

  testWidgets('offline sign-in shows the connection message', (tester) async {
    repo.loginFailure = const AppFailure.unavailable();
    await pumpApp(tester);

    await signIn(tester);

    expect(
      find.text(
        "Couldn't reach FarmWise. Check your connection and try again.",
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'a farmer lands on the farmer home, an expert on the expert home',
    (tester) async {
      await pumpApp(tester);
      await signIn(tester);
      expect(find.byType(FarmerHomeScreen), findsOneWidget);

      // Sign out from Account (F06) through the confirmation dialog, then
      // sign in as the expert.
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(AccountScreen.signOutKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AccountScreen.signOutKey));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      repo.loginUser = expertA;
      await signIn(tester, phone: '0900000003');
      expect(find.byType(ExpertHomeScreen), findsOneWidget);
    },
  );

  testWidgets(
    'A01-expired: an expired stored session shows the expired message',
    (tester) async {
      await tokens.save(
        token: 'old',
        expiresAt: fixedNow.subtract(const Duration(minutes: 1)),
      );
      await pumpApp(tester);

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        find.text('Your session expired. Sign in again to continue.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('A00-retry: offline startup offers Try again, which recovers', (
    tester,
  ) async {
    await tokens.save(
      token: 't',
      expiresAt: fixedNow.add(const Duration(minutes: 30)),
    );
    repo.meFailure = const AppFailure.unavailable();
    await pumpApp(tester);

    expect(
      find.text(
        "Couldn't check your session. Check your connection and try again.",
      ),
      findsOneWidget,
    );

    repo.meFailure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerHomeScreen), findsOneWidget);
  });
}
