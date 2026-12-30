import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/widgets/fw_search_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('matchesCropNameSearch', () {
    test('empty and whitespace-only queries match everything', () {
      expect(matchesCropNameSearch('Maize', ''), isTrue);
      expect(matchesCropNameSearch('Maize', '   '), isTrue);
    });

    test('matches a case-insensitive substring of the crop name', () {
      expect(matchesCropNameSearch('Maize', 'mai'), isTrue);
      expect(matchesCropNameSearch('Maize', 'MAIZE'), isTrue);
      expect(matchesCropNameSearch('Sweet Potato', 'potato'), isTrue);
    });

    test('trims the query before matching', () {
      expect(matchesCropNameSearch('Teff', '  tef  '), isTrue);
    });

    test('does not match a different crop name', () {
      expect(matchesCropNameSearch('Maize', 'tomato'), isFalse);
      expect(matchesCropNameSearch('Maize', 'maize leaf'), isFalse);
    });
  });

  testWidgets('typing reports the query and clear resets it', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final reported = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: FwTheme.light(),
        home: Scaffold(
          body: FwSearchField(
            controller: controller,
            hint: 'Search by crop name',
            clearLabel: 'Clear search',
            onChanged: reported.add,
          ),
        ),
      ),
    );

    expect(find.text('Search by crop name'), findsOneWidget);
    expect(find.byKey(FwSearchField.clearKey), findsNothing);

    await tester.enterText(find.byKey(FwSearchField.fieldKey), 'mai');
    await tester.pump();
    expect(reported, ['mai']);
    expect(find.byKey(FwSearchField.clearKey), findsOneWidget);

    await tester.tap(find.byKey(FwSearchField.clearKey));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(reported, ['mai', '']);
    expect(find.byKey(FwSearchField.clearKey), findsNothing);
  });
}
