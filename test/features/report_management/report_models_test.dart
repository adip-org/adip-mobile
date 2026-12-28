import 'package:adip_mobile/features/report_management/data/models/report_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportFilter', () {
    test('defaultLast30Days anchors to Addis Ababa (UTC+03) calendar date', () {
      // 2026-12-13T22:30:00Z is 2026-12-14T01:30:00+03:00 in Addis Ababa.
      final filter = ReportFilter.defaultLast30Days(
        DateTime.utc(2026, 12, 13, 22, 30),
      );

      expect(filter.toDay, DateTime.utc(2026, 12, 14));
      expect(filter.fromDay, DateTime.utc(2026, 11, 15));
      expect(filter.status, ReportStatusFilter.all);
      expect(filter.isValid, isTrue);
    });

    test(
      'converts inclusive EAT calendar dates to UTC half-open [from, to)',
      () {
        final filter = ReportFilter(
          fromDay: DateTime.utc(2026, 12, 9),
          toDay: DateTime.utc(2026, 12, 9),
          status: ReportStatusFilter.referred,
        );

        expect(filter.fromUtcStart, DateTime.utc(2026, 12, 8, 21));
        expect(filter.toUtcExclusiveEnd, DateTime.utc(2026, 12, 9, 21));
        expect(filter.toQueryParameters(limit: 20), {
          'from': '2026-12-08T21:00:00.000Z',
          'to': '2026-12-09T21:00:00.000Z',
          'status': 'referred',
          'limit': 20,
        });
      },
    );

    test('flags inverted date range as invalid', () {
      final invalid = ReportFilter(
        fromDay: DateTime.utc(2026, 12, 10),
        toDay: DateTime.utc(2026, 12, 9),
      );

      expect(invalid.isValid, isFalse);
    });
  });

  group('buildCropBreakdown', () {
    test('aggregates counts descending then alphabetically by crop name', () {
      final rows = [
        ReportRow(
          caseId: '00000000-0000-4000-8000-000000000001',
          cropName: 'Wheat',
          status: 'referred',
          createdAt: DateTime.utc(2026, 12, 9, 8),
          replySeconds: null,
        ),
        ReportRow(
          caseId: '00000000-0000-4000-8000-000000000002',
          cropName: 'Maize',
          status: 'answered',
          createdAt: DateTime.utc(2026, 12, 9, 9),
          replySeconds: 1800,
        ),
        ReportRow(
          caseId: '00000000-0000-4000-8000-000000000003',
          cropName: 'Maize',
          status: 'referred',
          createdAt: DateTime.utc(2026, 12, 9, 10),
          replySeconds: null,
        ),
        ReportRow(
          caseId: '00000000-0000-4000-8000-000000000004',
          cropName: 'Bean',
          status: 'answered',
          createdAt: DateTime.utc(2026, 12, 9, 11),
          replySeconds: 600,
        ),
      ];

      final breakdown = buildCropBreakdown(rows);
      expect(breakdown.map((b) => '${b.cropName}:${b.count}').toList(), [
        'Maize:2',
        'Bean:1',
        'Wheat:1',
      ]);
    });
  });

  group('formatReplyDuration', () {
    test('formats null, seconds, minutes, hours, and days cleanly', () {
      expect(formatReplyDuration(null), '—');
      expect(formatReplyDuration(45), '45s');
      expect(formatReplyDuration(2700), '45m');
      expect(formatReplyDuration(3599), '1h');
      expect(formatReplyDuration(5400), '1h 30m');
      expect(formatReplyDuration(90000), '1d 1h');
    });
  });
}
