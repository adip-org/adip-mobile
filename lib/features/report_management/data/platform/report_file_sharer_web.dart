import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../models/report_models.dart';
import '../repositories/report_repository.dart';

/// Browser download for Excel exports. There is no OS share sheet on web.
class PlatformReportFileSharer implements ReportFileSharer {
  @override
  Future<String> saveAndShare(ReportExportFile file) async {
    final safeName = _sanitizeFilename(file.filename);
    final blob = web.Blob(
      <JSUint8Array>[file.bytes.toJS].toJS,
      web.BlobPropertyBag(type: file.mimeType),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = safeName;
    anchor.click();
    web.URL.revokeObjectURL(url);
    return safeName;
  }

  @override
  Future<void> clearCachedReports() async {}

  String _sanitizeFilename(String rawName) {
    final cleaned = rawName
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final base = cleaned.isEmpty ? 'FarmWise-cases.xlsx' : cleaned;
    return base.endsWith('.xlsx') ? base : '$base.xlsx';
  }
}
