import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/report_management/data/models/report_models.dart';
import 'package:adip_mobile/features/report_management/presentation/widgets/report_summary_chart.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('bar fractions', () {
    test('pending/answered bars scale to the larger count', () {
      expect(reportBarFraction(5, 10), 0.5);
      expect(reportBarFraction(10, 10), 1);
      expect(reportBarFraction(0, 10), 0);
      expect(reportBarFraction(3, 0), 0);
    });

    test('average reply bar scales to 2 days and clamps', () {
      expect(averageReplyFraction(null), 0);
      expect(averageReplyFraction(24 * 60 * 60), 0.5);
      expect(averageReplyFraction(10 * 24 * 60 * 60), 1);
    });
  });

  testWidgets('chart shows pending, answered and average reply values', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FwTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: ReportSummaryChart(
            summary: ReportSummary(
              pending: 3,
              answered: 7,
              averageReplySeconds: 3600,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ReportSummaryChart.chartKey), findsOneWidget);
    expect(find.text('Case summary'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('1h'), findsOneWidget);
  });
}
