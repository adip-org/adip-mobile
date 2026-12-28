import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/account/presentation/widgets/account_sheet.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the sheet frame has a title and a 48dp close button', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FwTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAccountSheet<void>(
                context,
                (_) => const AccountSheetFrame(
                  title: 'Language',
                  children: [
                    ReadOnlyAccountField(
                      label: 'Staff ID',
                      value: 'EW-1',
                      helper: 'Set by your office.',
                    ),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('EW-1'), findsOneWidget);
    expect(find.text('Set by your office.'), findsOneWidget);
    final close = find.byKey(AccountSheetFrame.closeKey);
    expect(tester.getSize(close).height, greaterThanOrEqualTo(48));

    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsNothing);
  });
}
