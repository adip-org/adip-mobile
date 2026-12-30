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
import 'package:adip_mobile/features/report_management/data/models/report_models.dart';
import 'package:adip_mobile/features/report_management/data/repositories/fake_report_repository.dart';
import 'package:adip_mobile/features/report_management/data/repositories/report_repository.dart';
import 'package:adip_mobile/features/report_management/presentation/providers/report_providers.dart';
import 'package:adip_mobile/features/report_management/presentation/screens/reports_screen.dart';
import 'package:adip_mobile/features/report_management/presentation/widgets/report_summary_tiles.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth.dart';

class _ScriptedSharer implements ReportFileSharer {
  final List<ReportExportFile> shared = [];
  int clears = 0;

  @override
  Future<String> saveAndShare(ReportExportFile file) async {
    shared.add(file);
    return '/cache/reports/${file.filename}';
  }

  @override
  Future<void> clearCachedReports() async {
    clears++;
  }
}

class _MutableReportRepository implements ReportRepository {
  _MutableReportRepository(this.delegate);

  ReportRepository delegate;
  ReportFilter? lastSummaryFilter;
  ReportFilter? lastCasesFilter;

  @override
  Future<ReportExportFile> exportExcel(ReportFilter filter) =>
      delegate.exportExcel(filter);

  @override
  Future<ReportSummary> getSummary(ReportFilter filter) {
    lastSummaryFilter = filter;
    return delegate.getSummary(filter);
  }

  @override
  Future<ReportRowPage> listCases(
    ReportFilter filter, {
    String? cursor,
    int limit = 50,
  }) {
    lastCasesFilter = filter;
    return delegate.listCases(filter, cursor: cursor, limit: limit);
  }
}

Finder _filledButtonWithText(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is FilledButton),
);

Widget _wrapScreen(
  Widget child, {
  required ReportRepository repo,
  ReportFileSharer? sharer,
  List<Override> extraOverrides = const [],
}) {
  return ProviderScope(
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
      reportRepositoryProvider.overrideWithValue(repo),
      reportFileSharerProvider.overrideWithValue(sharer ?? _ScriptedSharer()),
      ...extraOverrides,
    ],
    child: MaterialApp(
      theme: FwTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  testWidgets('E04 renders KPIs, crop breakdown, and matching cases', (
    tester,
  ) async {
    final repo = FakeReportRepository(now: () => fixedNow);
    await tester.pumpWidget(_wrapScreen(const ReportsScreen(), repo: repo));
    await tester.pumpAndSettle();

    expect(find.text('Reports'), findsAtLeastNWidgets(1));
    expect(find.text('Adaa'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ReportSummaryTiles),
        matching: find.text('3'),
      ),
      findsNWidgets(2),
    );
    expect(
      find.descendant(
        of: find.byType(ReportSummaryTiles),
        matching: find.text('1h 5m'),
      ),
      findsOneWidget,
    );
    expect(find.text('Cases by crop'), findsOneWidget);
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('Matching cases (6)'), findsOneWidget);

    await tester.scrollUntilVisible(
      _filledButtonWithText('Export Excel'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final exportButtonFinder = _filledButtonWithText('Export Excel');
    final exportButton = tester.widget<FilledButton>(exportButtonFinder);
    expect(exportButton.onPressed, isNotNull);
  });

  testWidgets('E04 filter modal updates status filter accurately', (
    tester,
  ) async {
    final repo = _MutableReportRepository(
      FakeReportRepository(now: () => fixedNow),
    );
    await tester.pumpWidget(_wrapScreen(const ReportsScreen(), repo: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.filter_alt_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Filter reports'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Answered'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Apply filters'));
    await tester.pumpAndSettle();

    expect(repo.lastCasesFilter?.status, ReportStatusFilter.answered);
    expect(find.text('Matching cases (3)'), findsOneWidget);
  });

  testWidgets('E04 empty state disables Export Excel and resets filters', (
    tester,
  ) async {
    final repo = FakeReportRepository.empty(now: () => fixedNow);
    await tester.pumpWidget(_wrapScreen(const ReportsScreen(), repo: repo));
    await tester.pumpAndSettle();

    expect(find.text('No matching cases'), findsOneWidget);
    expect(find.text('Reset filters'), findsOneWidget);

    final exportButton = tester.widget<FilledButton>(
      _filledButtonWithText('Export Excel'),
    );
    expect(exportButton.onPressed, isNull);
  });

  testWidgets('E04 export downloads spreadsheet and triggers share chooser', (
    tester,
  ) async {
    final repo = FakeReportRepository(now: () => fixedNow);
    final sharer = _ScriptedSharer();
    await tester.pumpWidget(
      _wrapScreen(const ReportsScreen(), repo: repo, sharer: sharer),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      _filledButtonWithText('Export Excel'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(_filledButtonWithText('Export Excel'));
    await tester.pumpAndSettle();

    expect(find.text('Spreadsheet ready'), findsOneWidget);
    expect(find.text('FarmWise-cases-2026-12-13.xlsx'), findsOneWidget);

    await tester.tap(_filledButtonWithText('Share file'));
    await tester.pumpAndSettle();

    expect(sharer.shared, hasLength(1));
    expect(sharer.shared.first.filename, 'FarmWise-cases-2026-12-13.xlsx');
  });

  testWidgets('E04 error state recovers when tapping Retry', (tester) async {
    final mutable = _MutableReportRepository(
      FakeReportRepository.failing(
        const AppFailure.unavailable(),
        now: () => fixedNow,
      ),
    );
    await tester.pumpWidget(_wrapScreen(const ReportsScreen(), repo: mutable));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load reports"), findsOneWidget);

    mutable.delegate = FakeReportRepository(now: () => fixedNow);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Matching cases (6)'), findsOneWidget);
  });

  testWidgets('E01 hosts report summary tiles and opens /expert/reports', (
    tester,
  ) async {
    final repo = FakeReportRepository(now: () => fixedNow);
    final router = GoRouter(
      initialLocation: Routes.expertHome,
      routes: [
        GoRoute(
          path: Routes.expertHome,
          builder: (_, _) => const ExpertHomeScreen(),
        ),
        GoRoute(
          path: Routes.expertReports,
          builder: (_, _) => const ReportsScreen(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeUserProvider.overrideWithValue(expertA),
          appConfigProvider.overrideWithValue(testConfig),
          clockProvider.overrideWithValue(() => fixedNow),
          assignedLocationsProvider.overrideWithValue(const AsyncData([])),
          casePhotoProvider.overrideWith((ref, _) async => null),
          referralRepositoryProvider.overrideWithValue(
            FakeReferralRepository.withReferrals(),
          ),
          reportRepositoryProvider.overrideWithValue(repo),
          reportFileSharerProvider.overrideWithValue(_ScriptedSharer()),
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

    expect(find.text('Expert dashboard'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ReportSummaryTiles),
        matching: find.text('1h 5m'),
      ),
      findsOneWidget,
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open reports'));
    await tester.pumpAndSettle();

    expect(find.text('Matching cases (6)'), findsOneWidget);
  });

  testWidgets('E04 taps answered matching case to open referral detail', (
    tester,
  ) async {
    final answeredRow = ReportRow(
      caseId: FakeReferralRepository.referralA.caseId,
      cropName: 'Maize',
      status: 'answered',
      createdAt: fixedNow.subtract(const Duration(hours: 2)),
      replySeconds: 120,
    );
    final router = GoRouter(
      initialLocation: Routes.expertReports,
      routes: [
        GoRoute(
          path: Routes.expertReports,
          builder: (_, _) => const ReportsScreen(),
        ),
        GoRoute(
          path: Routes.expertReferral,
          builder: (_, state) => Text('referral:${state.pathParameters['id']}'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeUserProvider.overrideWithValue(expertA),
          appConfigProvider.overrideWithValue(testConfig),
          clockProvider.overrideWithValue(() => fixedNow),
          assignedLocationsProvider.overrideWithValue(const AsyncData([])),
          casePhotoProvider.overrideWith((ref, _) async => null),
          referralRepositoryProvider.overrideWithValue(
            FakeReferralRepository.withReferrals(),
          ),
          reportRepositoryProvider.overrideWithValue(
            FakeReportRepository(now: () => fixedNow, rows: [answeredRow]),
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

    await tester.ensureVisible(find.text('Maize, #000021'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maize, #000021'));
    await tester.pumpAndSettle();
    expect(
      find.text('referral:${FakeReferralRepository.referralA.id}'),
      findsOneWidget,
    );
  });
}
