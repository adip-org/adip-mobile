import 'dart:async';

import 'package:adip_mobile/core/widgets/fw_load_more.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpLoadMore(
    WidgetTester tester,
    Future<void> Function() onLoadMore,
  ) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FwLoadMore(
            onLoadMore: onLoadMore,
            label: 'Load more',
            errorLabel: 'Could not load more. Try again.',
          ),
        ),
      ),
    );
  }

  testWidgets('tap shows a spinner while pending, then the label returns', (
    tester,
  ) async {
    final pending = Completer<void>();
    var calls = 0;
    await pumpLoadMore(tester, () {
      calls++;
      return pending.future;
    });

    expect(find.text('Load more'), findsOneWidget);
    await tester.tap(find.byKey(FwLoadMore.buttonKey));
    await tester.pump();

    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Load more'), findsNothing);

    pending.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Load more'), findsOneWidget);
  });

  testWidgets('a throwing callback shows the error and re-enables the button', (
    tester,
  ) async {
    await pumpLoadMore(tester, () async => throw StateError('offline'));

    await tester.tap(find.byKey(FwLoadMore.buttonKey));
    await tester.pumpAndSettle();

    expect(find.text('Could not load more. Try again.'), findsOneWidget);
    expect(find.text('Load more'), findsOneWidget);
    final button = tester.widget<OutlinedButton>(
      find.byKey(FwLoadMore.buttonKey),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('a second tap while loading does not call back twice', (
    tester,
  ) async {
    final pending = Completer<void>();
    var calls = 0;
    await pumpLoadMore(tester, () {
      calls++;
      return pending.future;
    });

    await tester.tap(find.byKey(FwLoadMore.buttonKey));
    await tester.pump();
    await tester.tap(find.byKey(FwLoadMore.buttonKey));
    await tester.pump();

    expect(calls, 1);

    pending.complete();
    await tester.pumpAndSettle();
    expect(calls, 1);
  });
}
