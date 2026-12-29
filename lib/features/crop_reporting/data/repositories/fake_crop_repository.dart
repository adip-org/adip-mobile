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
  ];

  final Map<String, Uint8List> _photos = {};
  final Set<String> _photoUploadKeys = {};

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
  Future<CropCase> uploadPhoto(
    String caseId,
    PhotoSelection photo,
    String idempotencyKey,
  ) async {
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx < 0) throw const AppFailure(FailureKind.notFound);
    final current = _cases[idx];
    // CR-013: replaying the same upload key returns the case unchanged.
    if (_photoUploadKeys.contains('$caseId:$idempotencyKey')) {
      return current;
    }
    if (current.photoIds.length >= CropCase.maxPhotos) {
      throw const AppFailure(FailureKind.conflict);
    }
    _photoUploadKeys.add('$caseId:$idempotencyKey');
    final photoId = 'photo-$caseId-${current.photoIds.length + 1}';
    _photos['$caseId:$photoId'] = photo.bytes;
    final isFirstPhoto = current.photoIds.isEmpty;
    final updated = CropCase(
      id: current.id,
      cropName: current.cropName,
      woredaName: current.woredaName,
      symptoms: current.symptoms,
      // CR-013: only the first photo is assessed; extra photos keep the
      // existing status/assessment, matching the backend.
      status: isFirstPhoto ? CaseStatus.assessed : current.status,
      photoId: photoId,
      photoIds: [...current.photoIds, photoId],
      referralPending: current.referralPending,
      assessment: isFirstPhoto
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
    return updated;
  }

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) async =>
      CasePage(items: List.unmodifiable(_cases));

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
