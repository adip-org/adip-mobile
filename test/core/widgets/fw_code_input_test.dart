import 'package:adip_mobile/core/widgets/fw_code_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late TextEditingController controller;
  String? completed;
  const fieldKey = Key('code');

  setUp(() {
    controller = TextEditingController();
    completed = null;
  });

  Future<void> pump(WidgetTester tester, {String? error}) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: FwCodeInput(
            controller: controller,
            semanticLabel: 'Invite code',
            fieldKey: fieldKey,
            errorText: error,
            onCompleted: (v) => completed = v,
          ),
        ),
      ),
    ),
  );

  testWidgets('shows 8 boxes in two groups of four', (tester) async {
    await pump(tester);
    expect(find.text('–'), findsOneWidget);
  });

  testWidgets('pasting a code fills every box, upper-cased, without the dash', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byKey(fieldKey), 'k7qm-3xpa');
    await tester.pump();

    expect(controller.text, 'K7QM3XPA');
    for (final c in 'K7QM3XPA'.split('')) {
      expect(find.text(c), findsWidgets);
    }
    expect(completed, 'K7QM3XPA');
  });

  testWidgets('only letters and digits, at most 8', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(fieldKey), 'ab!@ 12cd ef99');
    await tester.pump();
    expect(controller.text, 'AB12CDEF');
  });

  testWidgets('shows the error text under the boxes', (tester) async {
    await pump(tester, error: 'This invite code is not valid.');
    expect(find.text('This invite code is not valid.'), findsOneWidget);
  });
}
