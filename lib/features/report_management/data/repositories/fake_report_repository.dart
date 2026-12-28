import 'dart:typed_data';

import 'package:intl/intl.dart';

import '../../../../core/network/app_failure.dart';
import '../models/report_models.dart';
import 'report_repository.dart';

/// Deterministic offline mock implementation for `USE_MOCKS=true` and widget tests.
class FakeReportRepository implements ReportRepository {
  FakeReportRepository({
    DateTime Function()? now,
    List<ReportRow>? rows,
    this.failure,
  }) : _now = now ?? DateTime.now,
       _customRows = rows;

  FakeReportRepository.empty({DateTime Function()? now})
    : _now = now ?? DateTime.now,
      _customRows = const [],
      failure = null;

  FakeReportRepository.failing(this.failure, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      _customRows = null;

  final DateTime Function() _now;
  final List<ReportRow>? _customRows;
  final AppFailure? failure;

  List<ReportRow> _seedRows() {
    if (_customRows != null) return _customRows;
    final anchor = _now().toUtc();
    return [
      ReportRow(
        caseId: '00000000-0000-4000-8000-000000000101',
        cropName: 'Maize',
        status: 'answered',
        createdAt: anchor.subtract(const Duration(hours: 6)),
        replySeconds: 2700,
      ),
      ReportRow(
        caseId: '00000000-0000-4000-8000-000000000102',
        cropName: 'Wheat',
        status: 'referred',
        createdAt: anchor.subtract(const Duration(days: 1, hours: 3)),
        replySeconds: null,
      ),
      ReportRow(
        caseId: '00000000-0000-4000-8000-000000000103',
        cropName: 'Maize',
        status: 'referred',
        createdAt: anchor.subtract(const Duration(days: 2, hours: 5)),
        replySeconds: null,
      ),
      ReportRow(
        caseId: '00000000-0000-4000-8000-000000000104',
        cropName: 'Tomato',
        status: 'answered',
        createdAt: anchor.subtract(const Duration(days: 4, hours: 2)),
        replySeconds: 5400,
      ),
      ReportRow(
        caseId: '00000000-0000-4000-8000-000000000105',
        cropName: 'Teff',
        status: 'answered',
        createdAt: anchor.subtract(const Duration(days: 7, hours: 4)),
        replySeconds: 3600,
      ),
      ReportRow(
        caseId: '00000000-0000-4000-8000-000000000106',
        cropName: 'Maize',
        status: 'referred',
        createdAt: anchor.subtract(const Duration(days: 10, hours: 1)),
        replySeconds: null,
      ),
    ];
  }

  List<ReportRow> _applyFilter(ReportFilter filter) {
    if (failure != null) throw failure!;
    if (!filter.isValid) {
      throw const AppFailure(
        FailureKind.validation,
        fieldErrors: {
          'to': ['End time must be after start time.'],
        },
      );
    }
    final from = filter.fromUtcStart;
    final to = filter.toUtcExclusiveEnd;
    final statusApi = filter.status.apiValue;

    return _seedRows().where((row) {
      if (row.createdAt.isBefore(from) || !row.createdAt.isBefore(to)) {
        return false;
      }
      if (statusApi != null && row.status != statusApi) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<ReportRowPage> listCases(
    ReportFilter filter, {
    String? cursor,
    int limit = 50,
  }) async {
    final matching = _applyFilter(filter);
    final offset = int.tryParse(cursor ?? '0') ?? 0;
    if (offset >= matching.length) {
      return const ReportRowPage(items: [], nextCursor: null);
    }
    final end = (offset + limit) < matching.length
        ? offset + limit
        : matching.length;
    return ReportRowPage(
      items: matching.sublist(offset, end),
      nextCursor: end < matching.length ? '$end' : null,
    );
  }

  @override
  Future<ReportSummary> getSummary(ReportFilter filter) async {
    final matching = _applyFilter(filter);
    var pending = 0;
    var answered = 0;
    var replySum = 0;
    var replyCount = 0;

    for (final row in matching) {
      if (row.status == 'referred') pending++;
      if (row.status == 'answered') {
        answered++;
        if (row.replySeconds != null) {
          replySum += row.replySeconds!;
          replyCount++;
        }
      }
    }

    return ReportSummary(
      pending: pending,
      answered: answered,
      averageReplySeconds: replyCount > 0
          ? (replySum / replyCount).round()
          : null,
    );
  }

  @override
  Future<ReportExportFile> exportExcel(ReportFilter filter) async {
    _applyFilter(filter);
    final dateTag = DateFormat('yyyy-MM-dd').format(_now().toUtc());
    // Minimal ZIP/XLSX magic header bytes for deterministic offline mock share.
    final bytes = Uint8List.fromList(const [
      0x50,
      0x4B,
      0x03,
      0x04,
      0x14,
      0x00,
      0x00,
      0x00,
    ]);
    return ReportExportFile(
      filename: 'FarmWise-cases-$dateTag.xlsx',
      bytes: bytes,
    );
  }
}
