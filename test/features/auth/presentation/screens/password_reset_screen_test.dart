import 'package:adip_mobile/app/app.dart';
import 'package:adip_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:adip_mobile/features/auth/presentation/screens/password_reset_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  late ScriptedAuthRepository repo;

  setUp(() {
    repo = ScriptedAuthRepository();
  });

  Future<void> pumpToReset(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: authOverrides(repo, MemoryTokenStorage()),
        child: const FarmWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
    // The link sits below the fold of the 800x600 test screen.
    await tester.ensureVisible(find.byKey(LoginScreen.forgotPasswordKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(LoginScreen.forgotPasswordKey));
    await tester.pumpAndSettle();
  }

  testWidgets('A06 requests a code with generic wording, then resets', (
    tester,
  ) async {
    await pumpToReset(tester);
    expect(find.text('Reset your password'), findsOneWidget);

    await tester.enterText(
      find.byKey(PasswordResetScreen.phoneFieldKey),
      '911223344',
    );
    await tester.tap(find.byKey(PasswordResetScreen.submitKey));
    await tester.pumpAndSettle();

    expect(repo.resetRequestCalls, 1);
    expect(repo.lastResetPhone, '+251911223344');
    expect(
      find.textContaining('If this phone number is registered'),
      findsWidgets,
    );

    await tester.enterText(
      find.byKey(PasswordResetScreen.codeFieldKey),
      '123456',
    );
    await tester.enterText(
      find.byKey(PasswordResetScreen.passwordFieldKey),
      'a-new-password-1',
    );
    await tester.tap(find.byKey(PasswordResetScreen.submitKey));
    await tester.pumpAndSettle();

    expect(repo.resetConfirmCalls, 1);
    expect(find.textContaining('Password updated'), findsOneWidget);
  });

  testWidgets('A06 wrong code shows the generic invalid-code message', (
    tester,
  ) async {
    await pumpToReset(tester);
    await tester.enterText(
      find.byKey(PasswordResetScreen.phoneFieldKey),
      '911223344',
    );
    await tester.tap(find.byKey(PasswordResetScreen.submitKey));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(PasswordResetScreen.codeFieldKey),
      '000000',
    );
    await tester.enterText(
      find.byKey(PasswordResetScreen.passwordFieldKey),
      'a-new-password-1',
    );
    await tester.tap(find.byKey(PasswordResetScreen.submitKey));
    await tester.pumpAndSettle();

    expect(find.textContaining('That code is not valid'), findsOneWidget);
  });
}
