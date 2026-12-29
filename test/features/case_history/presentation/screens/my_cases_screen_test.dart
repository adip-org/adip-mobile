import 'dart:convert';
import 'dart:typed_data';

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/widgets/fw_search_field.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/case_history/presentation/screens/my_cases_screen.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/fake_crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/unread_badge_provider.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth.dart';

class _ZeroUnreadBadge extends UnreadBadgeController {
  @override
  int build() => 0;
}

void main() {
  final pixelBytes = Uint8List.fromList(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgS8AAAAASUVORK5CYII=',
    ),
  );

  // FakeCropRepository seeds Maize (answered) and Tomato (waiting).
  Future<void> pumpCases(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeUserProvider.overrideWithValue(farmerA),
          cropRepositoryProvider.overrideWithValue(
            FakeCropRepository(now: () => fixedNow),
          ),
          unreadBadgeProvider.overrideWith(_ZeroUnreadBadge.new),
          casePhotoProvider.overrideWith((ref, _) async => pixelBytes),
        ],
        child: MaterialApp(
          theme: FwTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MyCasesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('F03 search filters loaded cases by crop name', (tester) async {
    await pumpCases(tester);
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('Tomato'), findsOneWidget);

    await tester.enterText(find.byKey(FwSearchField.fieldKey), 'mai');
    await tester.pumpAndSettle();
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('Tomato'), findsNothing);

    await tester.tap(find.byKey(FwSearchField.clearKey));
    await tester.pumpAndSettle();
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('Tomato'), findsOneWidget);
  });

  testWidgets('F03 search combines with the status chip', (tester) async {
    await pumpCases(tester);

    // Maize is answered, so Waiting + "maize" matches nothing.
    await tester.tap(find.text('Waiting'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('Maize'), findsNothing);

    await tester.enterText(find.byKey(FwSearchField.fieldKey), 'maize');
    await tester.pumpAndSettle();
    expect(find.text('No matches for your search.'), findsOneWidget);
    expect(
      find.text(
        'Try a different crop name. Search only looks at cases already loaded.',
      ),
      findsOneWidget,
    );

    // Switching the chip keeps the query and now matches.
    await tester.tap(find.text('Answered'));
    await tester.pumpAndSettle();
    expect(find.text('Maize'), findsOneWidget);
  });

  testWidgets('F03 search with no match shows the no-matches card', (
    tester,
  ) async {
    await pumpCases(tester);

    await tester.enterText(find.byKey(FwSearchField.fieldKey), 'banana');
    await tester.pumpAndSettle();
    expect(find.text('No matches for your search.'), findsOneWidget);
    expect(find.text('Maize'), findsNothing);
    expect(find.text('Tomato'), findsNothing);
  });
}
