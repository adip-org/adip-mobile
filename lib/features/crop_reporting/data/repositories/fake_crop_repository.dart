import 'dart:convert';
import 'dart:typed_data';

import '../../../../core/network/app_failure.dart';
import '../models/crop_models.dart';
import 'crop_repository.dart';

/// Deterministic fixture repository for `USE_MOCKS=true` so every farmer
/// screen (F01–F04) works completely offline without hitting port 3002.
class FakeCropRepository implements CropRepository {
  FakeCropRepository({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  static const _woredaA = '00000000-0000-4000-8000-000000000011';
  static const _maizeId = '00000000-0000-4000-8000-000000000101';
  static const _teffId = '00000000-0000-4000-8000-000000000102';
  static const _tomatoId = '00000000-0000-4000-8000-000000000103';

  static final Uint8List _samplePng = Uint8List.fromList(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgS8AAAAASUVORK5CYII=',
    ),
  );

  static const _crops = [
    LookupItem(id: _maizeId, name: 'Maize'),
    LookupItem(id: _teffId, name: 'Teff'),
    LookupItem(id: _tomatoId, name: 'Tomato'),
  ];

  static const _areas = [
    LookupItem(id: _woredaA, name: "Ada'a"),
    LookupItem(id: '00000000-0000-4000-8000-000000000012', name: 'Dugda'),
  ];

  late final List<CropCase> _cases = [
    CropCase(
      id: '00000000-0000-4000-8000-000000000021',
      cropName: 'Maize',
      woredaName: "Ada'a",
      symptoms: 'Yellow-brown spots on the lower leaves.',
      status: CaseStatus.answered,
      photoId: '00000000-0000-4000-8000-000000000201',
      photoIds: const ['00000000-0000-4000-8000-000000000201'],
      referralPending: false,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.uncertain,
        label: 'Leaf discoloration',
        confidence: 0.42,
      ),
      workerReply: WorkerReplySnapshot(
        id: '00000000-0000-4000-8000-000000000051',
        caseId: '00000000-0000-4000-8000-000000000021',
        action: ReplyAction.advise,
        message: 'Check nearby plants and arrange a field inspection.',
        createdAt: _now().subtract(const Duration(hours: 2)),
      ),
      createdAt: _now().subtract(const Duration(days: 1)),
      referredAt: _now().subtract(const Duration(hours: 18)),
    ),
    CropCase(
      id: '00000000-0000-4000-8000-000000000022',
      cropName: 'Tomato',
      woredaName: "Ada'a",
      symptoms: 'Dark spots spreading along the stem.',
      status: CaseStatus.assessed,
      photoId: '00000000-0000-4000-8000-000000000202',
      photoIds: const ['00000000-0000-4000-8000-000000000202'],
      referralPending: false,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.successful,
        label: 'Early blight (example)',
        confidence: 0.78,
      ),
      createdAt: _now().subtract(const Duration(hours: 6)),
    ),
    CropCase(
      id: '00000000-0000-4000-8000-000000000023',
      cropName: 'Maize',
      woredaName: "Ada'a",
      symptoms: 'Leaves are curling at the edges.',
      status: CaseStatus.photoRequested,
      photoId: '00000000-0000-4000-8000-000000000203',
      photoIds: const ['00000000-0000-4000-8000-000000000203'],
      referralPending: false,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.uncertain,
        label: 'Leaf discoloration',
        confidence: 0.38,
      ),
      workerReply: WorkerReplySnapshot(
        id: '00000000-0000-4000-8000-000000000052',
        caseId: '00000000-0000-4000-8000-000000000023',
        action: ReplyAction.requestClearerPhoto,
        message: 'Please send a closer photo of one affected leaf.',
        createdAt: _now().subtract(const Duration(hours: 1)),
      ),
      createdAt: _now().subtract(const Duration(days: 2)),
      referredAt: _now().subtract(const Duration(days: 1)),
    ),
  ];

  final Map<String, Uint8List> _photos = {};
  final Map<String, CropCase> _photoUploadsByKey = {};

  @override
  Future<LookupPage> listAdminAreas({String? cursor, int limit = 20}) async =>
      const LookupPage(items: _areas);

  @override
  Future<List<AssignedLocation>> listAssignedLocations() async => const [
    AssignedLocation(
      regionId: 'region-oromia',
      regionName: 'Oromia',
      zoneId: 'zone-east-shewa',
      zoneName: 'East Shewa',
      woredaId: _woredaA,
      woredaName: "Ada'a",
    ),
  ];

  @override
  Future<LookupPage> listCrops({String? cursor, int limit = 20}) async =>
      const LookupPage(items: _crops);

  @override
  Future<CropCase> createCase(CaseInput input, {String? idempotencyKey}) async {
    final id = idempotencyKey ?? 'mock-${_cases.length + 1}';
    final existing = _cases.where((c) => c.id == id).firstOrNull;
    if (existing != null) return existing;
    final cropName =
        _crops.where((c) => c.id == input.cropId).firstOrNull?.name ?? 'Maize';
    final created = CropCase(
      id: id,
      cropName: cropName,
      woredaName: "Ada'a",
      symptoms: input.symptoms,
      status: CaseStatus.submitted,
      referralPending: false,
      createdAt: _now().toUtc(),
    );
    _cases.insert(0, created);
    return created;
  }

  @override
  Future<CropCase> updateCase(String caseId, CaseInput input) async {
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx < 0) throw const AppFailure(FailureKind.notFound);
    final current = _cases[idx];
    final updated = CropCase(
      id: current.id,
      cropName:
          _crops.where((c) => c.id == input.cropId).firstOrNull?.name ??
          current.cropName,
      woredaName: current.woredaName,
      symptoms: input.symptoms,
      status: current.status,
      photoId: current.photoId,
      photoIds: current.photoIds,
      referralPending: current.referralPending,
      assessment: current.assessment,
      workerReply: current.workerReply,
      createdAt: current.createdAt,
      referredAt: current.referredAt,
    );
    _cases[idx] = updated;
    return updated;
  }

  @override
  Future<CropCase> updateSymptoms(String caseId, String symptoms) async {
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx < 0) throw const AppFailure(FailureKind.notFound);
    final current = _cases[idx];
    // CR-007: the fake has no referral-opened state; answered is its
    // boundary, matching the server rule's outer limit.
    if (!current.canEditOrDelete) {
      throw const AppFailure(FailureKind.conflict);
    }
    final updated = current.copyWith(symptoms: symptoms.trim());
    _cases[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteCase(String caseId) async {
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx < 0) throw const AppFailure(FailureKind.notFound);
    if (!_cases[idx].canEditOrDelete) {
      throw const AppFailure(FailureKind.conflict);
    }
    _cases.removeAt(idx);
    _photos.removeWhere((key, _) => key.startsWith('$caseId:'));
  }

  @override
  Future<CropCase> uploadPhoto(
    String caseId,
    PhotoSelection photo,
    String idempotencyKey,
  ) async {
    final replay = _photoUploadsByKey['$caseId:$idempotencyKey'];
    if (replay != null) return replay;
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx < 0) throw const AppFailure(FailureKind.notFound);
    final current = _cases[idx];
    // CR-013: at most CropCase.maxPhotos photos per case, like the backend.
    if (current.photoIds.length >= CropCase.maxPhotos) {
      throw const AppFailure(FailureKind.conflict);
    }
    final photoId = 'photo-$caseId-${current.photoIds.length + 1}';
    _photos['$caseId:$photoId'] = photo.bytes;
    final isFirstPhoto = current.photoIds.isEmpty;
    // CR-006: a photo sent after the worker asked for a clearer one goes
    // back to the expert and is re-assessed. CR-013: otherwise only the
    // first photo is assessed; extra photos keep the current result.
    final isResubmission = current.needsClearerPhoto;
    final reassess = isFirstPhoto || isResubmission;
    final updated = CropCase(
      id: current.id,
      cropName: current.cropName,
      woredaName: current.woredaName,
      symptoms: current.symptoms,
      status: isResubmission
          ? CaseStatus.referred
          : isFirstPhoto
          ? CaseStatus.assessed
          : current.status,
      photoId: photoId,
      photoIds: [...current.photoIds, photoId],
      referralPending: isResubmission ? false : current.referralPending,
      assessment: reassess
          ? const AssessmentSnapshot(
              outcome: AssessmentOutcome.successful,
              label: 'Sample AI result',
              confidence: 0.84,
            )
          : current.assessment,
      workerReply: current.workerReply,
      createdAt: current.createdAt,
      referredAt: current.referredAt,
    );
    _cases[idx] = updated;
    _photoUploadsByKey['$caseId:$idempotencyKey'] = updated;
    return updated;
  }

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) async {
    // Offset cursor, like the server's opaque one: newest first, [limit] each.
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = (start + limit).clamp(0, _cases.length);
    return CasePage(
      items: List.unmodifiable(_cases.sublist(start.clamp(0, end), end)),
      nextCursor: end < _cases.length ? '$end' : null,
    );
  }

  @override
  Future<CropCase> getCase(String caseId) async {
    final found = _cases.where((c) => c.id == caseId).firstOrNull;
    if (found == null) throw const AppFailure(FailureKind.notFound);
    return found;
  }

  @override
  Future<CropCase> referCase(String caseId, String idempotencyKey) async {
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx < 0) throw const AppFailure(FailureKind.notFound);
    final current = _cases[idx];
    final updated = CropCase(
      id: current.id,
      cropName: current.cropName,
      woredaName: current.woredaName,
      symptoms: current.symptoms,
      status: CaseStatus.referred,
      photoId: current.photoId,
      photoIds: current.photoIds,
      referralPending: false,
      assessment: current.assessment,
      workerReply: current.workerReply,
      createdAt: current.createdAt,
      referredAt: _now().toUtc(),
    );
    _cases[idx] = updated;
    return updated;
  }

  @override
  Future<Uint8List> fetchPhotoBytes(String caseId, String photoId) async =>
      _photos['$caseId:$photoId'] ?? _samplePng;
}
