import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/account/presentation/widgets/account_rows.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: FwTheme.light(),
      home: Scaffold(body: child),
    ),
  );

  testWidgets('a row is at least 56dp tall and taps when tappable', (
    tester,
  ) async {
    var taps = 0;
    await pump(
      tester,
      AccountCard(
        children: [
          const AccountRow(
            icon: Icons.phone_outlined,
            label: 'Phone number',
            value: '+251 900 000 001',
          ),
          AccountRow(
            icon: Icons.lock_outline,
            label: 'Password',
            value: 'Change password',
            onTap: () => taps++,
          ),
        ],
      ),
    );

    expect(find.byType(Divider), findsOneWidget);
    expect(
      tester.getSize(find.byType(AccountRow).first).height,
      greaterThanOrEqualTo(56),
    );
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    await tester.tap(find.text('Change password'));
    expect(taps, 1);
  });

  testWidgets('the section label is a heading', (tester) async {
    await pump(tester, const AccountSectionLabel('Settings'));
    expect(
      tester.getSemantics(find.text('Settings')),
      matchesSemantics(label: 'Settings', isHeader: true),
    );
  });
}
