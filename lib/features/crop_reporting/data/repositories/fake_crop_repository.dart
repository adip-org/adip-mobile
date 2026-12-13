import 'dart:convert';
import 'dart:typed_data';

import '../../../../core/network/app_failure.dart';
import '../models/crop_models.dart';
import 'crop_repository.dart';

/// Deterministic fake repository using the contract fixture UUIDs
/// (docs/contracts/mobile-contracts.md §3).
class FakeCropRepository implements CropRepository {
  FakeCropRepository({
    this.latency = const Duration(milliseconds: 120),
    this.startEmpty = false,
  }) {
    if (!startEmpty) {
      _cases.addAll(_seedCases);
    }
  }

  final Duration latency;
  final bool startEmpty;

  final List<CropCase> _cases = [];
  final Map<String, Uint8List> _photos = {};

  static const _woredas = [
    LookupItem(
      id: '00000000-0000-4000-8000-000000000011',
      name: 'Demo woreda A',
    ),
    LookupItem(
      id: '00000000-0000-4000-8000-000000000012',
      name: 'Demo woreda B',
    ),
  ];

  static const _crops = [
    LookupItem(id: '00000000-0000-4000-8000-000000000101', name: 'Maize'),
    LookupItem(id: '00000000-0000-4000-8000-000000000102', name: 'Tomato'),
    LookupItem(id: '00000000-0000-4000-8000-000000000103', name: 'Wheat'),
  ];

  static final List<CropCase> _seedCases = [
    CropCase(
      id: '00000000-0000-4000-8000-000000000021',
      cropName: 'Maize',
      symptoms: 'Yellow-brown spots on the leaves.',
      status: CaseStatus.answered,
      photoId: '00000000-0000-4000-8000-000000000201',
      referralPending: false,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.uncertain,
        reason: 'uncertain',
      ),
      workerReply: WorkerReplySnapshot(
        id: '00000000-0000-4000-8000-000000000061',
        action: ReplyAction.advise,
        message: 'Please arrange a field inspection with your local extension worker.',
        createdAt: DateTime.utc(2026, 12, 9, 10, 5),
        caseId: '00000000-0000-4000-8000-000000000021',
      ),
      createdAt: DateTime.utc(2026, 12, 9, 9, 0),
      referredAt: DateTime.utc(2026, 12, 9, 9, 5),
      woredaName: 'Demo woreda A',
      displayReference: 'FW-001',
    ),
    CropCase(
      id: '00000000-0000-4000-8000-000000000022',
      cropName: 'Tomato',
      symptoms: 'Sample symptom description.',
      status: CaseStatus.assessed,
      photoId: '00000000-0000-4000-8000-000000000202',
      referralPending: false,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.successful,
        label: 'Early blight (preliminary)',
        confidence: 0.78,
      ),
      createdAt: DateTime.utc(2026, 12, 9, 8, 30),
      woredaName: 'Demo woreda A',
      displayReference: 'FW-002',
    ),
    CropCase(
      id: '00000000-0000-4000-8000-000000000023',
      cropName: 'Wheat',
      symptoms: 'Orange rust streaks along the stem.',
      status: CaseStatus.answered,
      photoId: '00000000-0000-4000-8000-000000000203',
      referralPending: false,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.uncertain,
        reason: 'uncertain',
      ),
      workerReply: WorkerReplySnapshot(
        id: '00000000-0000-4000-8000-000000000062',
        action: ReplyAction.advise,
        message: 'Sample stem rust guidance from your woreda office.',
        createdAt: DateTime.utc(2026, 12, 9, 9, 30),
        caseId: '00000000-0000-4000-8000-000000000023',
      ),
      createdAt: DateTime.utc(2026, 12, 9, 7, 30),
      referredAt: DateTime.utc(2026, 12, 9, 7, 35),
      woredaName: 'Demo woreda A',
      displayReference: 'FW-003',
    ),
  ];

  // Minimal valid 1x1 PNG for deterministic fake photo retrieval.
  static final Uint8List _samplePng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );

  @override
  Future<LookupPage> listAdminAreas({String? cursor, int limit = 20}) async {
    await Future<void>.delayed(latency);
    return const LookupPage(items: _woredas);
  }

  @override
  Future<LookupPage> listCrops({String? cursor, int limit = 20}) async {
    await Future<void>.delayed(latency);
    return const LookupPage(items: _crops);
  }

  @override
  Future<CropCase> saveCase(String caseId, CaseInput input) async {
    await Future<void>.delayed(latency);
    final existingIdx = _cases.indexWhere((c) => c.id == caseId);
    final crop = _crops.firstWhere(
      (c) => c.id == input.cropId,
      orElse: () => throw const AppFailure(FailureKind.validation),
    );
    final woreda = _woredas.firstWhere(
      (w) => w.id == input.woredaId,
      orElse: () => throw const AppFailure(FailureKind.validation),
    );
    if (existingIdx >= 0) {
      final existing = _cases[existingIdx];
      if (existing.cropName == crop.name &&
          existing.symptoms == input.symptoms.trim()) {
        return existing;
      }
      throw const AppFailure(FailureKind.conflict);
    }
    final created = CropCase(
      id: caseId,
      cropName: crop.name,
      symptoms: input.symptoms.trim(),
      status: CaseStatus.submitted,
      referralPending: false,
      createdAt: DateTime.now().toUtc(),
      woredaName: woreda.name,
    );
    _cases.insert(0, created);
    return created;
  }

  @override
  Future<CropCase> uploadPhoto(
    String caseId,
    PhotoSelection photo,
    String idempotencyKey,
  ) async {
    await Future<void>.delayed(latency);
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx < 0) throw const AppFailure(FailureKind.notFound);
    final photoId = 'photo-$caseId';
    _photos[photoId] = photo.bytes;
    final updated = _cases[idx].copyWith(
      photoId: photoId,
      status: CaseStatus.assessed,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.successful,
        label: 'Leaf spot (preliminary)',
        confidence: 0.74,
      ),
    );
    _cases[idx] = updated;
    return updated;
  }

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) async {
    await Future<void>.delayed(latency);
    return CasePage(items: List.unmodifiable(_cases));
  }

  @override
  Future<CropCase> getCase(String caseId) async {
    await Future<void>.delayed(latency);
    final found = _cases.where((c) => c.id == caseId).firstOrNull;
    if (found == null) throw const AppFailure(FailureKind.notFound);
    return found;
  }

  @override
  Future<CropCase> referCase(String caseId, String idempotencyKey) async {
    await Future<void>.delayed(latency);
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx < 0) throw const AppFailure(FailureKind.notFound);
    final current = _cases[idx];
    if (current.status == CaseStatus.referred ||
        current.status == CaseStatus.answered) {
      return current;
    }
    final updated = current.copyWith(
      status: CaseStatus.referred,
      referralPending: false,
      referredAt: DateTime.now().toUtc(),
    );
    _cases[idx] = updated;
    return updated;
  }

  @override
  Future<Uint8List> fetchPhotoBytes(String caseId, String photoId) async {
    await Future<void>.delayed(latency);
    return _photos[photoId] ?? _samplePng;
  }
}
