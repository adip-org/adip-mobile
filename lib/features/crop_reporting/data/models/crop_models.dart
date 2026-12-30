import 'dart:typed_data';

/// OpenAPI `Lookup`: `{id, name}`.
class LookupItem {
  const LookupItem({required this.id, required this.name});

  factory LookupItem.fromJson(Map<String, dynamic> json) =>
      LookupItem(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}

/// Authenticated user's registered geographical hierarchy: region › zone › woreda.
class AssignedLocation {
  const AssignedLocation({
    this.regionId,
    this.regionName,
    this.zoneId,
    this.zoneName,
    required this.woredaId,
    required this.woredaName,
  });

  factory AssignedLocation.fromJson(Map<String, dynamic> json) =>
      AssignedLocation(
        regionId: json['regionId'] as String?,
        regionName: json['regionName'] as String?,
        zoneId: json['zoneId'] as String?,
        zoneName: json['zoneName'] as String?,
        woredaId: json['woredaId'] as String,
        woredaName: json['woredaName'] as String,
      );

  final String? regionId;
  final String? regionName;
  final String? zoneId;
  final String? zoneName;
  final String woredaId;
  final String woredaName;
}

/// OpenAPI `LookupPage`: `{items, nextCursor}`.
class LookupPage {
  const LookupPage({required this.items, this.nextCursor});

  factory LookupPage.fromJson(Map<String, dynamic> json) => LookupPage(
    items: [
      for (final item in json['items'] as List)
        LookupItem.fromJson(item as Map<String, dynamic>),
    ],
    nextCursor: json['nextCursor'] as String?,
  );

  final List<LookupItem> items;
  final String? nextCursor;
}

/// Case lifecycle status from the backend contract.
enum CaseStatus {
  submitted('submitted'),
  assessed('assessed'),
  referred('referred'),
  answered('answered'),
  photoRequested('photo_requested'),
  unknown('unknown');

  const CaseStatus(this.wire);
  final String wire;

  static CaseStatus fromWire(Object? value) => CaseStatus.values.firstWhere(
    (s) => s.wire == value,
    orElse: () => CaseStatus.unknown,
  );
}

/// Preliminary AI assessment outcome.
enum AssessmentOutcome {
  pending('pending'),
  successful('successful'),
  uncertain('uncertain'),
  unsupported('unsupported'),
  failed('failed'),
  unknown('unknown');

  const AssessmentOutcome(this.wire);
  final String wire;

  static AssessmentOutcome fromWire(Object? value) =>
      AssessmentOutcome.values.firstWhere(
        (o) => o.wire == value,
        orElse: () => AssessmentOutcome.unknown,
      );
}

/// OpenAPI `Assessment`: `{outcome, label, confidence, reason}`.
class AssessmentSnapshot {
  const AssessmentSnapshot({
    required this.outcome,
    this.label,
    this.confidence,
    this.reason,
  });

  factory AssessmentSnapshot.fromJson(Map<String, dynamic> json) =>
      AssessmentSnapshot(
        outcome: AssessmentOutcome.fromWire(json['outcome']),
        label: json['label'] as String?,
        confidence: (json['confidence'] as num?)?.toDouble(),
        reason: json['reason'] as String?,
      );

  final AssessmentOutcome outcome;
  final String? label;
  final double? confidence;
  final String? reason;
}

/// Extension worker reply action.
enum ReplyAction {
  advise('advise'),
  requestClearerPhoto('request_clearer_photo'),
  unknown('unknown');

  const ReplyAction(this.wire);
  final String wire;

  static ReplyAction fromWire(Object? value) => ReplyAction.values.firstWhere(
    (a) => a.wire == value,
    orElse: () => ReplyAction.unknown,
  );
}

/// E03 verdict on the preliminary AI label (CR-009).
enum CorrectionVerdict {
  correct('correct'),
  partlyCorrect('partly_correct'),
  incorrect('incorrect');

  const CorrectionVerdict(this.wire);
  final String wire;

  static CorrectionVerdict? fromWire(Object? value) =>
      CorrectionVerdict.values.where((v) => v.wire == value).firstOrNull;
}

/// OpenAPI `Reply`: `{id, action, message, createdAt, caseId}` plus the
/// optional CR-009 correction (`correctionVerdict`, `correctedLabel`).
/// Older snapshots without the correction fields parse as no correction.
class WorkerReplySnapshot {
  const WorkerReplySnapshot({
    required this.id,
    required this.action,
    required this.message,
    required this.createdAt,
    required this.caseId,
    this.correctionVerdict,
    this.correctedLabel,
  });

  factory WorkerReplySnapshot.fromJson(Map<String, dynamic> json) =>
      WorkerReplySnapshot(
        id: json['id'] as String,
        action: ReplyAction.fromWire(json['action']),
        message: json['message'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        caseId: json['caseId'] as String,
        correctionVerdict: CorrectionVerdict.fromWire(
          json['correctionVerdict'],
        ),
        correctedLabel: json['correctedLabel'] as String?,
      );

  final String id;
  final ReplyAction action;
  final String message;
  final DateTime createdAt;
  final String caseId;
  final CorrectionVerdict? correctionVerdict;
  final String? correctedLabel;
}

/// OpenAPI `Case`.
class CropCase {
  const CropCase({
    required this.id,
    required this.cropName,
    required this.symptoms,
    required this.status,
    required this.referralPending,
    required this.createdAt,
    this.photoId,
    this.photoIds = const [],
    this.assessment,
    this.workerReply,
    this.referredAt,
    this.woredaName,
    this.displayReference,
  });

  factory CropCase.fromJson(Map<String, dynamic> json) => CropCase(
    id: json['id'] as String,
    cropName: json['cropName'] as String,
    symptoms: json['symptoms'] as String,
    status: CaseStatus.fromWire(json['status']),
    photoId: json['photoId'] as String?,
    // CR-013: older payloads without photoIds fall back to the one photo.
    photoIds: json['photoIds'] is List
        ? [for (final id in json['photoIds'] as List) id as String]
        : [if (json['photoId'] is String) json['photoId'] as String],
    referralPending: json['referralPending'] as bool? ?? false,
    assessment: json['assessment'] is Map<String, dynamic>
        ? AssessmentSnapshot.fromJson(
            json['assessment'] as Map<String, dynamic>,
          )
        : null,
    workerReply: json['workerReply'] is Map<String, dynamic>
        ? WorkerReplySnapshot.fromJson(
            json['workerReply'] as Map<String, dynamic>,
          )
        : null,
    createdAt: DateTime.parse(json['createdAt'] as String),
    referredAt: json['referredAt'] != null
        ? DateTime.parse(json['referredAt'] as String)
        : null,
    woredaName: json['woredaName'] as String?,
    displayReference: json['reference'] as String?,
  );

  final String id;
  final String cropName;
  final String symptoms;
  final CaseStatus status;
  final String? photoId;

  /// CR-013: every photo on the case, oldest first (maximum 5).
  /// [photoId] is the newest of these.
  final List<String> photoIds;
  final bool referralPending;
  final AssessmentSnapshot? assessment;
  final WorkerReplySnapshot? workerReply;
  final DateTime createdAt;
  final DateTime? referredAt;
  final String? woredaName;
  final String? displayReference;

  String get shortRef =>
      displayReference ?? 'FW-${id.substring(0, 6).toUpperCase()}';

  bool get isWaiting =>
      status == CaseStatus.submitted ||
      status == CaseStatus.assessed ||
      status == CaseStatus.referred ||
      status == CaseStatus.photoRequested;

  /// CR-006: the worker asked for a clearer photo and the case is
  /// waiting on the farmer to send a replacement.
  bool get needsClearerPhoto => status == CaseStatus.photoRequested;

  bool get canRequestReview =>
      status == CaseStatus.assessed && !referralPending;

  /// CR-007: edit/delete is offered until a worker replies. The server is
  /// authoritative about the earlier boundary (worker opened the
  /// referral) and answers 409, which the screen surfaces.
  bool get canEditOrDelete =>
      status != CaseStatus.answered && workerReply == null;

  /// CR-013: maximum photos per case, matching the backend cap.
  static const int maxPhotos = 5;

  bool get canAddPhoto =>
      status != CaseStatus.answered && photoIds.length < maxPhotos;

  CropCase copyWith({
    String? symptoms,
    CaseStatus? status,
    String? photoId,
    List<String>? photoIds,
    bool? referralPending,
    AssessmentSnapshot? assessment,
    WorkerReplySnapshot? workerReply,
    DateTime? referredAt,
  }) => CropCase(
    id: id,
    cropName: cropName,
    symptoms: symptoms ?? this.symptoms,
    status: status ?? this.status,
    photoId: photoId ?? this.photoId,
    photoIds: photoIds ?? this.photoIds,
    referralPending: referralPending ?? this.referralPending,
    assessment: assessment ?? this.assessment,
    workerReply: workerReply ?? this.workerReply,
    createdAt: createdAt,
    referredAt: referredAt ?? this.referredAt,
    woredaName: woredaName,
    displayReference: displayReference,
  );
}

/// OpenAPI `CasePage`: `{items, nextCursor}`.
class CasePage {
  const CasePage({required this.items, this.nextCursor});

  factory CasePage.fromJson(Map<String, dynamic> json) => CasePage(
    items: [
      for (final item in json['items'] as List)
        CropCase.fromJson(item as Map<String, dynamic>),
    ],
    nextCursor: json['nextCursor'] as String?,
  );

  final List<CropCase> items;
  final String? nextCursor;
}

/// OpenAPI `CaseInput`: `{cropId, symptoms, woredaId}`.
class CaseInput {
  const CaseInput({
    required this.cropId,
    required this.symptoms,
    required this.woredaId,
  });

  final String cropId;
  final String symptoms;
  final String woredaId;

  Map<String, dynamic> toJson() => {
    'cropId': cropId,
    'symptoms': symptoms.trim(),
    'woredaId': woredaId,
  };
}

/// Validated in-memory photo ready for multipart upload.
class PhotoSelection {
  const PhotoSelection({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;

  static const int maxBytes = 5 * 1024 * 1024; // 5 MiB

  /// Validates JPEG/PNG magic bytes and size without trusting file extension.
  static String? detectMime(Uint8List data) {
    if (data.length >= 3 &&
        data[0] == 0xFF &&
        data[1] == 0xD8 &&
        data[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (data.length >= 8 &&
        data[0] == 0x89 &&
        data[1] == 0x50 &&
        data[2] == 0x4E &&
        data[3] == 0x47 &&
        data[4] == 0x0D &&
        data[5] == 0x0A &&
        data[6] == 0x1A &&
        data[7] == 0x0A) {
      return 'image/png';
    }
    return null;
  }
}
