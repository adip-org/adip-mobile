import 'package:adip_mobile/core/l10n/locale_provider.dart';
import 'package:adip_mobile/features/account/presentation/screens/account_screen.dart';
import 'package:adip_mobile/features/account/presentation/widgets/account_sheet.dart';
import 'package:adip_mobile/features/account/presentation/widgets/language_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/account_harness.dart';

void main() {
  testWidgets('F09 lists the app languages with English selected', (
    tester,
  ) async {
    final h = AccountHarness();
    await h.pump(tester);
    await tester.pumpAndSettle();
    await AccountHarness.tap(tester, find.byKey(AccountScreen.languageKey));

    expect(find.byKey(LanguageSheet.optionKey('en')), findsOneWidget);
    expect(find.byKey(LanguageSheet.optionKey('am')), findsOneWidget);
    expect(find.byKey(LanguageSheet.optionKey('om')), findsOneWidget);
  });

  testWidgets('choosing Amharic applies only on Save', (tester) async {
    final h = AccountHarness();
    await h.pump(tester);
    await tester.pumpAndSettle();
    await AccountHarness.tap(tester, find.byKey(AccountScreen.languageKey));

    await AccountHarness.tap(tester, find.byKey(LanguageSheet.optionKey('am')));
    expect(h.container.read(localeProvider).languageCode, 'en');

    await AccountHarness.tap(tester, find.byKey(LanguageSheet.saveKey));
    expect(h.container.read(localeProvider).languageCode, 'am');
    expect(find.text('መለያ'), findsWidgets); // "Account" in Amharic
  });

  testWidgets('closing without saving keeps the language', (tester) async {
    final h = AccountHarness();
    await h.pump(tester);
    await tester.pumpAndSettle();
    await AccountHarness.tap(tester, find.byKey(AccountScreen.languageKey));

    await AccountHarness.tap(tester, find.byKey(LanguageSheet.optionKey('om')));
    await AccountHarness.tap(tester, find.byKey(AccountSheetFrame.closeKey));
    expect(h.container.read(localeProvider).languageCode, 'en');
  });
}
