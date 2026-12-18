import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/network/app_failure.dart';
import '../models/report_models.dart';
import '../repositories/report_repository.dart';

/// Saves exported `.xlsx` bytes into private app cache and opens the OS share sheet.
/// Never writes to public downloads/gallery and clears cached files on sign-out.
class PlatformReportFileSharer implements ReportFileSharer {
  static const _channel = MethodChannel('com.farmwise.adip/report_export');

  @override
  Future<String> saveAndShare(ReportExportFile file) async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      try {
        final path = await _channel.invokeMethod<String>('saveAndShare', {
          'filename': file.filename,
          'mimeType': file.mimeType,
          'bytes': file.bytes,
        });
        if (path == null || path.isEmpty) {
          throw const AppFailure(FailureKind.unknown, code: 'SHARE_FAILED');
        }
        return path;
      } on MissingPluginException {
        throw const AppFailure(FailureKind.unknown, code: 'SHARE_UNAVAILABLE');
      } on PlatformException {
        throw const AppFailure(FailureKind.unknown, code: 'SHARE_FAILED');
      }
    }

    final dir = _desktopCacheDir();
    await dir.create(recursive: true);
    final safeName = _sanitizeFilename(file.filename);
    final outFile = File('${dir.path}${Platform.pathSeparator}$safeName');
    await outFile.writeAsBytes(file.bytes, flush: true);
    return outFile.path;
  }

  @override
  Future<void> clearCachedReports() async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      try {
        await _channel.invokeMethod<void>('clearCachedReports');
      } on MissingPluginException {
        // Ignore on unsupported platforms or widget test environments.
      } on PlatformException {
        // Ignore cache cleanup failure during sign-out.
      }
      return;
    }

    final dir = _desktopCacheDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  Directory _desktopCacheDir() => Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}farmwise_reports_cache',
  );

  String _sanitizeFilename(String rawName) {
    final cleaned = rawName
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final base = cleaned.isEmpty ? 'FarmWise-cases.xlsx' : cleaned;
    return base.endsWith('.xlsx') ? base : '$base.xlsx';
  }
}
