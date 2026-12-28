import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/widgets/fw_centered_empty_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'FwCenteredEmptyState renders icon, title, body, and filled action',
    (tester) async {
      var tapped = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: FwTheme.light(),
          home: Scaffold(
            body: FwCenteredEmptyState(
              icon: const Icon(Icons.notifications_none),
              title: 'No notifications yet',
              body: 'Expert replies will appear here.',
              actionLabel: 'View my cases',
              onAction: () => tapped++,
            ),
          ),
        ),
      );

      expect(find.text('No notifications yet'), findsOneWidget);
      expect(find.text('Expert replies will appear here.'), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'View my cases');
      expect(button, findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));

      await tester.tap(button);
      expect(tapped, 1);
    },
  );

  testWidgets(
    'FwCenteredEmptyState renders outlined action when secondaryAction is true',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FwTheme.light(),
          home: Scaffold(
            body: FwCenteredEmptyState(
              icon: const Icon(Icons.warning_amber_rounded),
              title: 'This case is unavailable',
              body: 'It may have been removed.',
              actionLabel: 'Back to cases',
              onAction: () {},
              secondaryAction: true,
            ),
          ),
        ),
      );

      final button = find.widgetWithText(OutlinedButton, 'Back to cases');
      expect(button, findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    },
  );
}
