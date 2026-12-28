import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/widgets/fw_select_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {double textScale = 1.0}) {
  return MaterialApp(
    theme: FwTheme.light(),
    builder: (context, appChild) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: appChild!,
    ),
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  testWidgets('renders label, hint, >=48dp target, and semantic label', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        FwSelectField<String>(
          tapKey: const Key('crop-select'),
          label: 'Crop',
          hint: 'Choose a crop',
          value: null,
          itemLabel: (s) => s,
          sheetBuilder: (_) => const SizedBox.shrink(),
        ),
      ),
    );

    expect(find.text('Crop'), findsOneWidget);
    expect(find.text('Choose a crop'), findsOneWidget);

    final size = tester.getSize(find.byKey(const Key('crop-select')));
    expect(size.height, greaterThanOrEqualTo(48));

    final semantics = tester.getSemantics(find.byKey(const Key('crop-select')));
    expect(semantics.label, contains('Crop: Choose a crop'));
  });

  testWidgets(
    'opens bottom sheet, filters when >8 items, and returns selection',
    (tester) async {
      String? picked;
      final crops = [
        'Barley',
        'Chickpea',
        'Coffee',
        'Enset',
        'Faba bean',
        'Maize',
        'Sorghum',
        'Teff',
        'Tomato',
        'Wheat',
      ];

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => FwSelectField<String>(
              tapKey: const Key('crop-select'),
              label: 'Crop',
              hint: 'Choose a crop',
              value: picked,
              itemLabel: (s) => s,
              onChanged: (v) => setState(() => picked = v),
              sheetBuilder: (ctx) => FwSelectSheet<String>(
                title: 'Choose a crop',
                items: crops,
                itemLabel: (s) => s,
                searchHint: 'Search',
                noMatchesText: 'No matches.',
                selected: picked,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('crop-select')));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'tef');
      await tester.pumpAndSettle();

      expect(find.text('Teff'), findsOneWidget);
      expect(find.text('Maize'), findsNothing);

      await tester.tap(find.text('Teff'));
      await tester.pumpAndSettle();

      expect(picked, 'Teff');
      expect(find.text('Teff'), findsOneWidget);
    },
  );

  testWidgets('shows loading, error retry, and empty search states in sheet', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      _wrap(
        FwSelectSheet<String>(
          title: 'Choose a crop',
          isLoading: true,
          itemLabel: (s) => s,
          searchHint: 'Search',
          noMatchesText: 'No matches.',
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        FwSelectSheet<String>(
          key: const ValueKey('error-sheet'),
          title: 'Choose a crop',
          errorText: "Couldn't load the list.",
          retryLabel: 'Retry',
          onRetry: () => retried = true,
          itemLabel: (s) => s,
          searchHint: 'Search',
          noMatchesText: 'No matches.',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load the list."), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);

    await tester.pumpWidget(
      _wrap(
        FwSelectSheet<String>(
          key: const ValueKey('short-list-sheet'),
          title: 'Choose a crop',
          items: const ['Maize'],
          itemLabel: (s) => s,
          searchHint: 'Search',
          noMatchesText: 'No matches.',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('does not overflow at 200% text scale', (tester) async {
    await tester.pumpWidget(
      _wrap(
        FwSelectField<String>(
          tapKey: const Key('crop-select'),
          label: 'Crop',
          hint: 'Choose a crop',
          value: 'Ethiopian kale',
          leadingIcon: Icons.eco_outlined,
          itemLabel: (s) => s,
          sheetBuilder: (_) => const SizedBox.shrink(),
        ),
        textScale: 2.0,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Ethiopian kale'), findsOneWidget);
  });

  testWidgets('syncs controlled value updates without stale internal state', (
    tester,
  ) async {
    String? current;
    late StateSetter outerSetState;

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) {
            outerSetState = setState;
            return FwSelectField<String>(
              tapKey: const Key('crop-select'),
              label: 'Crop',
              hint: 'Choose a crop',
              value: current,
              itemLabel: (s) => s,
              sheetBuilder: (_) => const SizedBox.shrink(),
            );
          },
        ),
      ),
    );

    expect(find.text('Choose a crop'), findsOneWidget);
    outerSetState(() => current = 'Wheat');
    await tester.pump();
    expect(find.text('Wheat'), findsOneWidget);
  });
}
