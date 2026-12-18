import 'dart:typed_data';

/// API status filter values accepted by `GET /v1/worker/reports/*`.
enum ReportStatusFilter {
  all,
  referred,
  answered;

  String? get apiValue => switch (this) {
    ReportStatusFilter.all => null,
    ReportStatusFilter.referred => 'referred',
    ReportStatusFilter.answered => 'answered',
  };
}

/// Inclusive Addis Ababa (UTC+03) calendar date range and optional status filter.
class ReportFilter {
  const ReportFilter({
    required this.fromDay,
    required this.toDay,
    this.status = ReportStatusFilter.all,
  });

  /// Default 30-day window ending on today's Addis Ababa (UTC+03) calendar date.
  factory ReportFilter.defaultLast30Days(DateTime nowUtc) {
    final eatNow = nowUtc.toUtc().add(addisAbabaOffset);
    final end = DateTime.utc(eatNow.year, eatNow.month, eatNow.day);
    final start = end.subtract(const Duration(days: 29));
    return ReportFilter(fromDay: start, toDay: end);
  }

  static const Duration addisAbabaOffset = Duration(hours: 3);

  /// Date-only UTC calendar date representing the first selected EAT day.
  final DateTime fromDay;

  /// Date-only UTC calendar date representing the last inclusive selected EAT day.
  final DateTime toDay;

  final ReportStatusFilter status;

  bool get isValid => !toDay.isBefore(fromDay);

  /// Start instant of [fromDay] 00:00 in Addis Ababa (UTC+03), encoded in UTC.
  DateTime get fromUtcStart =>
      DateTime.utc(fromDay.year, fromDay.month, fromDay.day)
          .subtract(addisAbabaOffset);

  /// Half-open end instant (`[from, to)`), i.e. next day 00:00 EAT in UTC.
  DateTime get toUtcExclusiveEnd =>
      DateTime.utc(toDay.year, toDay.month, toDay.day)
          .add(const Duration(days: 1))
          .subtract(addisAbabaOffset);

  Map<String, dynamic> toQueryParameters({String? cursor, int? limit}) {
    final statusValue = status.apiValue;
    return {
      'from': fromUtcStart.toIso8601String(),
      'to': toUtcExclusiveEnd.toIso8601String(),
      'status': ?statusValue,
      'cursor': ?cursor,
      'limit': ?limit,
    };
  }

  ReportFilter copyWith({
    DateTime? fromDay,
    DateTime? toDay,
    ReportStatusFilter? status,
  }) => ReportFilter(
    fromDay: fromDay ?? this.fromDay,
    toDay: toDay ?? this.toDay,
    status: status ?? this.status,
  );

  bool sameAs(ReportFilter other) =>
      fromDay.year == other.fromDay.year &&
      fromDay.month == other.fromDay.month &&
      fromDay.day == other.fromDay.day &&
      toDay.year == other.toDay.year &&
      toDay.month == other.toDay.month &&
      toDay.day == other.toDay.day &&
      status == other.status;

  @override
  bool operator ==(Object other) => other is ReportFilter && sameAs(other);

  @override
  int get hashCode => Object.hash(
    fromDay.year,
    fromDay.month,
    fromDay.day,
    toDay.year,
    toDay.month,
    toDay.day,
    status,
  );
}

/// OpenAPI `ReportRow`: `{caseId, cropName, status, createdAt, replySeconds}`.
class ReportRow {
  const ReportRow({
    required this.caseId,
    required this.cropName,
    required this.status,
    required this.createdAt,
    required this.replySeconds,
  });

  factory ReportRow.fromJson(Map<String, dynamic> json) => ReportRow(
    caseId: json['caseId'] as String,
    cropName: json['cropName'] as String,
    status: json['status'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    replySeconds: (json['replySeconds'] as num?)?.toInt(),
  );

  final String caseId;
  final String cropName;
  final String status;
  final DateTime createdAt;
  final int? replySeconds;

  String get shortRef {
    final compact = caseId.replaceAll('-', '').toUpperCase();
    return compact.length <= 6
        ? '#$compact'
        : '#${compact.substring(compact.length - 6)}';
  }
}

/// OpenAPI `ReportRowPage`: `{items, nextCursor}`.
class ReportRowPage {
  const ReportRowPage({required this.items, this.nextCursor});

  factory ReportRowPage.fromJson(Map<String, dynamic> json) => ReportRowPage(
    items: [
      for (final item in json['items'] as List)
        ReportRow.fromJson(item as Map<String, dynamic>),
    ],
    nextCursor: json['nextCursor'] as String?,
  );

  final List<ReportRow> items;
  final String? nextCursor;
}

/// OpenAPI `Summary`: `{pending, answered, averageReplySeconds}`.
class ReportSummary {
  const ReportSummary({
    required this.pending,
    required this.answered,
    required this.averageReplySeconds,
  });

  factory ReportSummary.fromJson(Map<String, dynamic> json) => ReportSummary(
    pending: (json['pending'] as num).toInt(),
    answered: (json['answered'] as num).toInt(),
    averageReplySeconds: (json['averageReplySeconds'] as num?)?.toInt(),
  );

  final int pending;
  final int answered;
  final int? averageReplySeconds;

  bool get hasCases => pending > 0 || answered > 0;
}

/// Per-crop count item for `Cases by crop` horizontal flat bar visualization.
class CropCaseBreakdown {
  const CropCaseBreakdown({required this.cropName, required this.count});

  final String cropName;
  final int count;
}

/// Aggregates case counts per crop ordered descending by count then name.
List<CropCaseBreakdown> buildCropBreakdown(List<ReportRow> rows) {
  final counts = <String, int>{};
  for (final row in rows) {
    counts[row.cropName] = (counts[row.cropName] ?? 0) + 1;
  }
  final result = [
    for (final entry in counts.entries)
      CropCaseBreakdown(cropName: entry.key, count: entry.value),
  ];
  result.sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    return byCount != 0 ? byCount : a.cropName.compareTo(b.cropName);
  });
  return result;
}

/// Formats elapsed seconds cleanly for KPI tiles and case rows.
String formatReplyDuration(int? seconds) {
  if (seconds == null) return '—';
  final clamped = seconds < 0 ? 0 : seconds;
  if (clamped < 60) return '${clamped}s';
  final totalMinutes = (clamped / 60).round();
  if (totalMinutes < 60) return '${totalMinutes}m';
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours < 24) {
    return minutes == 0 ? '${hours}h' : '${hours}h ${minutes}m';
  }
  final days = hours ~/ 24;
  final remHours = hours % 24;
  return remHours == 0 ? '${days}d' : '${days}d ${remHours}h';
}

/// Downloaded Excel spreadsheet payload returned by `GET /v1/worker/reports/export`.
class ReportExportFile {
  const ReportExportFile({
    required this.filename,
    required this.bytes,
    this.mimeType =
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  });

  final String filename;
  final Uint8List bytes;
  final String mimeType;
}
