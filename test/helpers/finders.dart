import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pages build lazily: scroll until [finder] exists, then fully into view.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// Scrolls [finder] into view, then taps it.
Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls the field into view, then types into it.
Future<void> scrollAndEnter(
  WidgetTester tester,
  Finder field,
  String text,
) async {
  await scrollTo(tester, field);
  await tester.enterText(field, text);
}
