import 'dart:typed_data';

import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/report_management/data/models/report_models.dart';
import 'package:adip_mobile/features/report_management/data/repositories/http_report_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late HttpReportRepository repo;

  final filter = ReportFilter(
    fromDay: DateTime.utc(2026, 12, 9),
    toDay: DateTime.utc(2026, 12, 9),
    status: ReportStatusFilter.all,
  );

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://reports.test/v1'));
    adapter = DioAdapter(dio: dio);
    repo = HttpReportRepository(dio);
  });

  test('listCases parses rows and cursor from /worker/reports/cases', () async {
    adapter.onGet(
      '/worker/reports/cases',
      queryParameters: {
        'from': '2026-12-08T21:00:00.000Z',
        'to': '2026-12-09T21:00:00.000Z',
        'limit': 20,
      },
      (server) => server.reply(200, {
        'items': [
          {
            'caseId': '00000000-0000-4000-8000-000000000021',
            'cropName': 'Maize',
            'status': 'answered',
            'createdAt': '2026-12-09T09:00:00.000Z',
            'replySeconds': 3600,
          },
        ],
        'nextCursor': 'cursor-1',
      }),
    );

    final page = await repo.listCases(filter, limit: 20);
    expect(page.items, hasLength(1));
    expect(page.items.first.cropName, 'Maize');
    expect(page.items.first.replySeconds, 3600);
    expect(page.items.first.shortRef, '#000021');
    expect(page.nextCursor, 'cursor-1');
  });

  test('getSummary parses summary KPIs from /worker/reports/summary', () async {
    adapter.onGet(
      '/worker/reports/summary',
      queryParameters: {
        'from': '2026-12-08T21:00:00.000Z',
        'to': '2026-12-09T21:00:00.000Z',
      },
      (server) => server.reply(200, {
        'pending': 4,
        'answered': 7,
        'averageReplySeconds': 1850,
      }),
    );

    final summary = await repo.getSummary(filter);
    expect(summary.pending, 4);
    expect(summary.answered, 7);
    expect(summary.averageReplySeconds, 1850);
  });

  test(
    'exportExcel downloads XLSX bytes and sanitizes Content-Disposition filename',
    () async {
      final bytes = Uint8List.fromList([0x50, 0x4B, 0x03, 0x04, 0x14, 0x00]);
      adapter.onGet(
        '/worker/reports/export',
        queryParameters: {
          'from': '2026-12-08T21:00:00.000Z',
          'to': '2026-12-09T21:00:00.000Z',
        },
        (server) => server.reply(
          200,
          bytes,
          headers: {
            Headers.contentTypeHeader: [
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ],
            'content-disposition': [
              'attachment; filename="../FarmWise-cases-2026-12-18.xlsx"',
            ],
          },
        ),
      );

      final exported = await repo.exportExcel(filter);
      expect(exported.filename, 'FarmWise-cases-2026-12-18.xlsx');
      expect(exported.bytes, bytes);
    },
  );

  test('maps 403, 400 validation envelope, and 503 to AppFailure', () async {
    adapter.onGet(
      '/worker/reports/summary',
      queryParameters: {
        'from': '2026-12-08T21:00:00.000Z',
        'to': '2026-12-09T21:00:00.000Z',
      },
      (server) => server.reply(403, {
        'statusCode': 403,
        'code': 'FORBIDDEN',
        'message': 'Forbidden',
      }),
    );

    await expectLater(
      repo.getSummary(filter),
      throwsA(
        isA<AppFailure>().having((e) => e.kind, 'kind', FailureKind.forbidden),
      ),
    );

    adapter.onGet(
      '/worker/reports/cases',
      queryParameters: {
        'from': '2026-12-08T21:00:00.000Z',
        'to': '2026-12-09T21:00:00.000Z',
        'limit': 50,
      },
      (server) => server.reply(400, {
        'statusCode': 400,
        'code': 'VALIDATION_ERROR',
        'message': 'Invalid range',
        'fieldErrors': {
          'to': ['End time must be after start time.'],
        },
      }),
    );

    await expectLater(
      repo.listCases(filter),
      throwsA(
        isA<AppFailure>()
            .having((e) => e.kind, 'kind', FailureKind.validation)
            .having((e) => e.fieldErrors['to'], 'fieldErrors.to', [
              'End time must be after start time.',
            ]),
      ),
    );

    adapter.onGet(
      '/worker/reports/export',
      queryParameters: {
        'from': '2026-12-08T21:00:00.000Z',
        'to': '2026-12-09T21:00:00.000Z',
      },
      (server) => server.reply(503, {'statusCode': 503, 'code': 'UNAVAILABLE'}),
    );

    await expectLater(
      repo.exportExcel(filter),
      throwsA(
        isA<AppFailure>().having(
          (e) => e.kind,
          'kind',
          FailureKind.unavailable,
        ),
      ),
    );
  });
}
