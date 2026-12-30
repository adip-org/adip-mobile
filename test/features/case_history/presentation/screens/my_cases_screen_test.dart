import 'dart:convert';
import 'dart:typed_data';

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/widgets/fw_load_more.dart';
import 'package:adip_mobile/core/widgets/fw_search_field.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/case_history/presentation/screens/my_cases_screen.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/fake_crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/notifications/data/repositories/fake_notification_repository.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/notification_providers.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/unread_badge_provider.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth.dart';

class _ZeroUnreadBadge extends UnreadBadgeController {
  @override
  int build() => 0;
}

/// Pages 21 waiting cases with an offset cursor, like the fake repository:
/// the first page holds 20 and case 21 sits behind Load more.
class _TwentyOneCasesRepository extends Fake implements CropRepository {
  final _cases = [
    for (var i = 1; i <= 21; i++)
      CropCase(
        id: 'case-${i.toString().padLeft(2, '0')}',
        cropName: 'Crop ${i.toString().padLeft(2, '0')}',
        symptoms: 'Spots',
        status: CaseStatus.submitted,
        referralPending: false,
        createdAt: DateTime.utc(2026, 12, 13),
      ),
  ];

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) async {
    final start = (int.tryParse(cursor ?? '') ?? 0).clamp(0, _cases.length);
    final end = (start + limit).clamp(0, _cases.length);
    return CasePage(
      items: _cases.sublist(start, end),
      nextCursor: end < _cases.length ? '$end' : null,
    );
  }
}

Future<void> _pumpMyCases(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const MyCasesScreen())],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        activeUserProvider.overrideWithValue(farmerA),
        cropRepositoryProvider.overrideWithValue(_TwentyOneCasesRepository()),
        notificationRepositoryProvider.overrideWithValue(
          FakeNotificationRepository.empty(),
        ),
      ],
      child: MaterialApp.router(
        theme: FwTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('search (F03)', () {
    final pixelBytes = Uint8List.fromList(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgS8AAAAASUVORK5CYII=',
      ),
    );

    // FakeCropRepository seeds Maize (answered), Tomato (waiting) and a
    // second Maize waiting for a clearer photo (CR-006).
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
      expect(find.text('Maize'), findsNWidgets(2));
      expect(find.text('Tomato'), findsOneWidget);

      await tester.enterText(find.byKey(FwSearchField.fieldKey), 'mai');
      await tester.pumpAndSettle();
      expect(find.text('Maize'), findsNWidgets(2));
      expect(find.text('Tomato'), findsNothing);

      await tester.tap(find.byKey(FwSearchField.clearKey));
      await tester.pumpAndSettle();
      expect(find.text('Maize'), findsNWidgets(2));
      expect(find.text('Tomato'), findsOneWidget);
    });

    testWidgets('F03 search combines with the status chip', (tester) async {
      await pumpCases(tester);

      // Only a Maize case is answered, so Answered + "tomato" matches nothing.
      await tester.tap(find.text('Answered'));
      await tester.pumpAndSettle();
      expect(find.text('Maize'), findsOneWidget);
      expect(find.text('Tomato'), findsNothing);

      await tester.enterText(find.byKey(FwSearchField.fieldKey), 'tomato');
      await tester.pumpAndSettle();
      expect(find.text('No matches for your search.'), findsOneWidget);
      expect(
        find.text(
          'Try a different crop name. Search only looks at cases already loaded.',
        ),
        findsOneWidget,
      );

      // Switching the chip keeps the query and now matches.
      await tester.tap(find.text('Waiting'));
      await tester.pumpAndSettle();
      expect(find.text('Tomato'), findsOneWidget);
      expect(find.text('Maize'), findsNothing);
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
  });

  group('load more (F03)', () {
    testWidgets('Load more is visible and tapping it shows case 21', (
      tester,
    ) async {
      await _pumpMyCases(tester);

      expect(find.text('Crop 01'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(FwLoadMore.buttonKey),
        500,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Load more'), findsOneWidget);
      expect(find.text('Crop 21'), findsNothing);

      await tester.tap(find.byKey(FwLoadMore.buttonKey));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Crop 21'),
        500,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Crop 21'), findsOneWidget);
      expect(find.byKey(FwLoadMore.buttonKey), findsNothing);
    });

    testWidgets(
      'Answered filter matching nothing loaded still shows Load more, '
      'not the filtered-empty card, while more pages exist',
      (tester) async {
        await _pumpMyCases(tester);

        await tester.tap(find.text('Answered'));
        await tester.pumpAndSettle();

        expect(find.byKey(FwLoadMore.buttonKey), findsOneWidget);
        expect(find.text('Load more'), findsOneWidget);
        expect(find.text('No cases in this filter yet.'), findsNothing);
      },
    );
  });
}
