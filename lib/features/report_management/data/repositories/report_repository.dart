import '../models/report_models.dart';

/// Contract for extension-worker report queries and Excel exports.
abstract class ReportRepository {
  Future<ReportRowPage> listCases(
    ReportFilter filter, {
    String? cursor,
    int limit = 50,
  });

  Future<ReportSummary> getSummary(ReportFilter filter);

  Future<ReportExportFile> exportExcel(ReportFilter filter);
}

/// Abstraction over platform cache storage and share-sheet delivery.
abstract class ReportFileSharer {
  Future<String> saveAndShare(ReportExportFile file);

  Future<void> clearCachedReports();
}
