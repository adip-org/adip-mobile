import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/network/error_mapper.dart';
import '../models/report_models.dart';
import 'report_repository.dart';

/// Real Dio implementation against `REPORT_BASE_URL` (port 3006, base `/v1`).
class HttpReportRepository implements ReportRepository {
  HttpReportRepository(this._dio);

  final Dio _dio;

  @override
  Future<ReportRowPage> listCases(
    ReportFilter filter, {
    String? cursor,
    int limit = 50,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/worker/reports/cases',
        queryParameters: filter.toQueryParameters(cursor: cursor, limit: limit),
      );
      return ReportRowPage.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<ReportSummary> getSummary(ReportFilter filter) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/worker/reports/summary',
        queryParameters: filter.toQueryParameters(),
      );
      return ReportSummary.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<ReportExportFile> exportExcel(ReportFilter filter) async {
    try {
      final res = await _dio.get<List<int>>(
        '/worker/reports/export',
        queryParameters: filter.toQueryParameters(),
        options: Options(responseType: ResponseType.bytes),
      );
      final data = res.data;
      if (data == null || data.isEmpty) {
        throw const AppFailure.unknown();
      }
      final filename = _parseFilename(
        res.headers.value('content-disposition'),
      );
      return ReportExportFile(
        filename: filename,
        bytes: Uint8List.fromList(data),
      );
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  String _parseFilename(String? disposition) {
    if (disposition != null) {
      final match = RegExp(r'filename="([^"]+)"').firstMatch(disposition);
      final raw = match?.group(1);
      if (raw != null && raw.trim().isNotEmpty) {
        final safe = raw
            .split(RegExp(r'[/\\]'))
            .last
            .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
        if (safe.isNotEmpty) {
          return safe.endsWith('.xlsx') ? safe : '$safe.xlsx';
        }
      }
    }
    final dateTag = DateFormat('yyyy-MM-dd').format(DateTime.now().toUtc());
    return 'FarmWise-cases-$dateTag.xlsx';
  }
}
