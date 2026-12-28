import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/account/presentation/screens/account_screen.dart';
import 'package:adip_mobile/features/account/presentation/widgets/change_password_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/account_harness.dart';
import '../../../../helpers/fake_auth.dart';

void main() {
  Future<AccountHarness> openSheet(
    WidgetTester tester, {
    bool worker = false,
  }) async {
    final h = AccountHarness(user: worker ? expertA : farmerA);
    await h.pump(tester);
    await tester.pumpAndSettle();
    await AccountHarness.tap(tester, find.byKey(AccountScreen.passwordKey));
    return h;
  }

  Future<void> fill(
    WidgetTester tester, {
    required String current,
    required String next,
    String? confirm,
  }) async {
    await tester.enterText(find.byKey(ChangePasswordSheet.currentKey), current);
    await tester.enterText(find.byKey(ChangePasswordSheet.newKey), next);
    await tester.enterText(
      find.byKey(ChangePasswordSheet.confirmKey),
      confirm ?? next,
    );
    await AccountHarness.tap(tester, find.byKey(ChangePasswordSheet.submitKey));
  }

  testWidgets('F08 shows the three fields and the 8-character hint', (
    tester,
  ) async {
    await openSheet(tester);
    expect(find.text('Current password'), findsOneWidget);
    expect(find.text('New password'), findsOneWidget);
    expect(find.text('Confirm new password'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(find.text('Update password'), findsOneWidget);
  });

  testWidgets('short or mismatched passwords are caught before sending', (
    tester,
  ) async {
    final h = await openSheet(tester);
    await fill(tester, current: '', next: 'short', confirm: 'other');

    expect(find.text('Enter your current password.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(find.text("The passwords don't match."), findsOneWidget);
    expect(h.account.password, 'demo-password');
  });

  testWidgets('a wrong current password shows under that field only', (
    tester,
  ) async {
    final h = await openSheet(tester);
    await fill(tester, current: 'not-it', next: 'new-password-1');

    expect(find.text('Your current password is incorrect.'), findsOneWidget);
    expect(find.byKey(ChangePasswordSheet.submitKey), findsOneWidget);
    expect(h.account.password, 'demo-password');
  });

  testWidgets('offline shows a banner and keeps the sheet', (tester) async {
    final h = await openSheet(tester);
    h.account.failWith = const AppFailure.unavailable();
    await fill(tester, current: 'demo-password', next: 'new-password-1');

    expect(
      find.text(
        "Couldn't update your password. Check your connection and try again.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('E07: success closes the sheet and confirms', (tester) async {
    final h = await openSheet(tester, worker: true);
    await fill(tester, current: 'demo-password', next: 'new-password-1');

    expect(h.account.password, 'new-password-1');
    expect(find.byKey(ChangePasswordSheet.submitKey), findsNothing);
    expect(find.text('Password updated.'), findsOneWidget);
  });
}
