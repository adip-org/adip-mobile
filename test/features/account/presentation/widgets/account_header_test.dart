import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/account/presentation/widgets/account_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, AccountHeader header) =>
      tester.pumpWidget(
        MaterialApp(
          theme: FwTheme.light(),
          home: Scaffold(body: header),
        ),
      );

  testWidgets('shows initials, name, role and an Edit profile button', (
    tester,
  ) async {
    var edits = 0;
    await pump(
      tester,
      AccountHeader(
        title: 'Account',
        roleLabel: 'Farmer',
        editLabel: 'Edit profile',
        name: 'Abebe K.',
        initials: 'AK',
        onEdit: () => edits++,
      ),
    );

    expect(find.text('AK'), findsOneWidget);
    expect(find.text('Abebe K.'), findsOneWidget);
    expect(find.text('Farmer'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(AccountHeader.editKey)).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byKey(AccountHeader.editKey));
    expect(edits, 1);
  });

  testWidgets('while loading: a person icon and no edit button', (
    tester,
  ) async {
    await pump(
      tester,
      const AccountHeader(
        title: 'Account',
        roleLabel: 'Extension worker',
        editLabel: 'Edit profile',
      ),
    );

    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byKey(AccountHeader.editKey), findsNothing);
  });
}
