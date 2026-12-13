/// OpenAPI `Referral` plus the case fields the queue needs.
class ReferralSummary {
  const ReferralSummary({
    required this.id,
    required this.caseId,
    required this.woredaId,
    required this.createdAt,
    required this.cropName,
    required this.symptoms,
    required this.status,
    required this.photoId,
  });

  factory ReferralSummary.fromJson(Map<String, dynamic> json) {
    final cropCase = json['case'];
    if (cropCase is! Map<String, dynamic>) {
      throw const FormatException('referral case is missing');
    }
    return ReferralSummary(
      id: json['id'] as String,
      caseId: json['caseId'] as String,
      woredaId: json['woredaId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      cropName: cropCase['cropName'] as String,
      symptoms: cropCase['symptoms'] as String,
      status: ReferralCaseStatus.fromWire(cropCase['status']),
      photoId: cropCase['photoId'] as String?,
    );
  }

  final String id;
  final String caseId;
  final String woredaId;
  final DateTime createdAt;
  final String cropName;
  final String symptoms;
  final ReferralCaseStatus status;
  final String? photoId;

  bool get isAnswered => status == ReferralCaseStatus.answered;
}

enum ReviewReplyAction {
  advise('advise'),
  requestClearerPhoto('request_clearer_photo');

  const ReviewReplyAction(this.wire);
  final String wire;
}

class WorkerReply {
  const WorkerReply({
    required this.id,
    required this.action,
    required this.message,
    required this.createdAt,
    required this.caseId,
  });

  factory WorkerReply.fromJson(Map<String, dynamic> json) => WorkerReply(
    id: json['id'] as String,
    action: ReviewReplyAction.values.firstWhere(
      (action) => action.wire == json['action'],
      orElse: () => ReviewReplyAction.advise,
    ),
    message: json['message'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
    caseId: json['caseId'] as String,
  );

  final String id;
  final ReviewReplyAction action;
  final String message;
  final DateTime createdAt;
  final String caseId;
}

enum ReferralCaseStatus {
  submitted('submitted'),
  assessed('assessed'),
  referred('referred'),
  answered('answered'),
  unknown('unknown');

  const ReferralCaseStatus(this.wire);
  final String wire;

  static ReferralCaseStatus fromWire(Object? value) =>
      ReferralCaseStatus.values.firstWhere(
        (status) => status.wire == value,
        orElse: () => ReferralCaseStatus.unknown,
      );
}

class ReferralPage {
  const ReferralPage({required this.items, required this.nextCursor});

  factory ReferralPage.fromJson(Map<String, dynamic> json) {
    final raw = json['items'];
    if (raw is! List) throw const FormatException('referral items are missing');
    return ReferralPage(
      items: [
        for (final item in raw)
          ReferralSummary.fromJson(item as Map<String, dynamic>),
      ],
      nextCursor: json['nextCursor'] as String?,
    );
  }

  final List<ReferralSummary> items;
  final String? nextCursor;

  int get pendingCount => items.where((item) => !item.isAnswered).length;
  int get answeredCount => items.where((item) => item.isAnswered).length;
}
