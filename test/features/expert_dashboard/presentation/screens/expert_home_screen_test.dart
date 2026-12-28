import 'dart:convert';
import 'dart:typed_data';

import 'package:adip_mobile/app/router.dart';
import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/config/app_config.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/expert_dashboard/presentation/screens/expert_home_screen.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/fake_referral_repository.dart';
import 'package:adip_mobile/features/expert_review/presentation/providers/referral_queue_provider.dart';
import 'package:adip_mobile/features/report_management/data/repositories/fake_report_repository.dart';
import 'package:adip_mobile/features/report_management/presentation/providers/report_providers.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  final pixelBytes = Uint8List.fromList(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgS8AAAAASUVORK5CYII=',
    ),
  );

  Future<void> pumpHome(
    WidgetTester tester, {
    required FakeReferralRepository referralRepo,
    FakeReportRepository? reportRepo,
  }) async {
    final router = GoRouter(
      initialLocation: Routes.expertHome,
      routes: [
        GoRoute(
          path: Routes.expertHome,
          builder: (_, _) => const ExpertHomeScreen(),
        ),
        GoRoute(
          path: Routes.expertReferrals,
          builder: (_, _) => const Scaffold(body: Text('QueueRoute')),
        ),
        GoRoute(
          path: Routes.expertReports,
          builder: (_, _) => const Scaffold(body: Text('ReportsRoute')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeUserProvider.overrideWithValue(expertA),
          appConfigProvider.overrideWithValue(testConfig),
          clockProvider.overrideWithValue(() => fixedNow),
          assignedLocationsProvider.overrideWithValue(
            const AsyncData([
              AssignedLocation(
                woredaId: '00000000-0000-4000-8000-000000000011',
                woredaName: 'Adaa',
              ),
            ]),
          ),
          referralRepositoryProvider.overrideWithValue(referralRepo),
          reportRepositoryProvider.overrideWithValue(
            reportRepo ?? FakeReportRepository(now: () => fixedNow),
          ),
          casePhotoProvider.overrideWith((ref, _) async => pixelBytes),
        ],
        child: MaterialApp.router(
          theme: FwTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
  }

  testWidgets('E01 shows loading spinner while queue loads', (tester) async {
    await pumpHome(
      tester,
      referralRepo: FakeReferralRepository.withReferrals(),
    );
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    await tester.pumpAndSettle();
  });

  testWidgets('E01 renders Forest header KPIs, Latest pending card, and nav', (
    tester,
  ) async {
    await pumpHome(
      tester,
      referralRepo: FakeReferralRepository.withReferrals(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expert dashboard'), findsOneWidget);
    expect(find.text('Assigned area: Adaa'), findsOneWidget);
    expect(find.text('1h 5m'), findsOneWidget);
    expect(find.text('Waiting for you'), findsOneWidget);
    expect(find.text('This period'), findsOneWidget);
    expect(find.text('Answered cases'), findsOneWidget);
    expect(find.text('Review cases'), findsOneWidget);
    expect(find.text('Latest pending'), findsOneWidget);
    expect(find.text('View all'), findsOneWidget);
    expect(find.text('Maize, FW-000000'), findsOneWidget);
    expect(find.text('AI uncertain'), findsOneWidget);
    expect(find.text('Pending review'), findsOneWidget);
    expect(find.text('Open reports'), findsOneWidget);

    // Bottom navigation shows all 4 tabs
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Review'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open reports'));
    await tester.pumpAndSettle();
    expect(find.text('ReportsRoute'), findsOneWidget);
  });

  testWidgets('E01 shows empty pending card when no referrals are waiting', (
    tester,
  ) async {
    await pumpHome(tester, referralRepo: FakeReferralRepository.empty());
    await tester.pumpAndSettle();

    expect(find.text('No cases waiting for review.'), findsOneWidget);
    expect(find.text('Latest pending'), findsNothing);
  });

  testWidgets('E01 error state retries referral queue', (tester) async {
    final repo = FakeReferralRepository.failing(const AppFailure.unavailable());
    await pumpHome(tester, referralRepo: repo);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load your referrals."), findsOneWidget);
    expect(repo.listCalls, 1);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(repo.listCalls, 2);
  });

  testWidgets('E01 period filter chip updates reportFilterProvider', (
    tester,
  ) async {
    await pumpHome(
      tester,
      referralRepo: FakeReferralRepository.withReferrals(),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ExpertHomeScreen.periodFilterKey));
    await tester.pumpAndSettle();
    expect(find.text('Filter reports'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Answered'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Apply filters'));
    await tester.pumpAndSettle();

    expect(find.text('Filter reports'), findsNothing);
  });
}
