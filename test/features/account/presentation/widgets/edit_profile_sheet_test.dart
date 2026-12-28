import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/account/presentation/widgets/account_header.dart';
import 'package:adip_mobile/features/account/presentation/widgets/edit_profile_sheet.dart';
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
    await AccountHarness.tap(tester, find.byKey(AccountHeader.editKey));
    return h;
  }

  testWidgets('F07 is prefilled; saving a new name updates the account', (
    tester,
  ) async {
    final h = await openSheet(tester);
    expect(find.text('Edit profile'), findsWidgets);
    expect(find.text('Changes where your new reports are sent.'), findsOne);
    expect(find.text('900 000 001'), findsOneWidget);

    await tester.enterText(find.byKey(EditProfileSheet.nameKey), 'Almaz B.');
    await AccountHarness.tap(tester, find.byKey(EditProfileSheet.saveKey));

    expect(h.account.lastUpdate?.toJson(), {'fullName': 'Almaz B.'});
    expect(find.byKey(EditProfileSheet.saveKey), findsNothing); // closed
    expect(find.text('Profile updated.'), findsOneWidget);
    expect(find.text('Almaz B.'), findsNWidgets(2));
    expect(find.text('AB'), findsOneWidget);
  });

  testWidgets('saving with no changes just closes, without a request', (
    tester,
  ) async {
    final h = await openSheet(tester);
    await AccountHarness.tap(tester, find.byKey(EditProfileSheet.saveKey));
    expect(h.account.lastUpdate, isNull);
    expect(find.byKey(EditProfileSheet.saveKey), findsNothing);
  });

  testWidgets('an empty name or short phone is caught before sending', (
    tester,
  ) async {
    final h = await openSheet(tester);
    await tester.enterText(find.byKey(EditProfileSheet.nameKey), '  ');
    await tester.enterText(find.byKey(EditProfileSheet.phoneKey), '911');
    await AccountHarness.tap(tester, find.byKey(EditProfileSheet.saveKey));

    expect(find.text('Enter your name.'), findsOneWidget);
    expect(
      find.text('Enter the 9 digits after +251, starting with 9 or 7.'),
      findsOneWidget,
    );
    expect(h.account.lastUpdate, isNull);
  });

  testWidgets('a taken phone stays in the sheet with the error under it', (
    tester,
  ) async {
    final h = await openSheet(tester);
    await tester.enterText(find.byKey(EditProfileSheet.phoneKey), '900000002');
    await AccountHarness.tap(tester, find.byKey(EditProfileSheet.saveKey));

    expect(h.account.lastUpdate?.phone, '+251900000002');
    expect(
      find.text('Another account already uses this phone number.'),
      findsOneWidget,
    );
    expect(find.text('900 000 002'), findsOneWidget); // typed value kept
  });

  testWidgets('offline save shows a banner and keeps the sheet open', (
    tester,
  ) async {
    final h = await openSheet(tester);
    h.account.failWith = const AppFailure.unavailable();
    await tester.enterText(find.byKey(EditProfileSheet.nameKey), 'New name');
    await AccountHarness.tap(tester, find.byKey(EditProfileSheet.saveKey));

    expect(
      find.text(
        "Couldn't save your changes. Check your connection and try again.",
      ),
      findsOneWidget,
    );
    expect(find.byKey(EditProfileSheet.saveKey), findsOneWidget);
  });

  testWidgets('a farmer picks a new woreda through region › zone › woreda', (
    tester,
  ) async {
    final h = await openSheet(tester);
    final meCallsBefore = h.auth.meCalls;

    await AccountHarness.tap(tester, find.byKey(EditProfileSheet.woredaKey));
    expect(find.text('Choose region'), findsOneWidget);
    // The top picker list; the names also show on the screen and sheet.
    await AccountHarness.tap(tester, find.text('Oromia').last);
    expect(find.text('Choose zone'), findsOneWidget);
    await AccountHarness.tap(tester, find.text('East Shewa').last);
    expect(find.text('Choose woreda'), findsWidgets);
    await AccountHarness.tap(tester, find.text('Dugda'));

    expect(find.text('Dugda'), findsOneWidget); // now in the field
    expect(find.text('Oromia'), findsNWidgets(2)); // account row + sheet
    await AccountHarness.tap(tester, find.byKey(EditProfileSheet.saveKey));

    expect(
      h.account.lastUpdate?.woredaId,
      '00000000-0000-4000-8000-000000000012',
    );
    // The session re-reads /me so the new woreda reaches the rest of the app.
    expect(h.auth.meCalls, meCallsBefore + 1);
    expect(find.text('Dugda'), findsOneWidget); // account row
  });

  testWidgets('F07 shows region and zone; either opens the area picker', (
    tester,
  ) async {
    await openSheet(tester);
    expect(find.byKey(EditProfileSheet.regionKey), findsOneWidget);
    expect(find.text('East Shewa'), findsNWidgets(2)); // account row + sheet

    await AccountHarness.tap(tester, find.byKey(EditProfileSheet.zoneKey));
    expect(find.text('Choose region'), findsOneWidget);
    await AccountHarness.tap(tester, find.text('Amhara'));
    await AccountHarness.tap(tester, find.text('South Wello'));
    await AccountHarness.tap(tester, find.text('Tenta'));

    expect(find.text('Amhara'), findsOneWidget);
    expect(find.text('South Wello'), findsOneWidget);
    expect(find.text('Tenta'), findsOneWidget);
  });

  testWidgets('E06: staff ID and woreda are read-only, set by the office', (
    tester,
  ) async {
    await openSheet(tester, worker: true);
    expect(find.text('Oromia'), findsNWidgets(2)); // account row + sheet

    expect(find.text('EW-DEMO-0003'), findsNWidgets(2)); // row + sheet
    expect(find.text('Assigned woreda'), findsOneWidget);
    expect(
      find.text('Ask your office to change your staff ID or woreda.'),
      findsOneWidget,
    );
    expect(find.byKey(EditProfileSheet.woredaKey), findsNothing);
  });
}
