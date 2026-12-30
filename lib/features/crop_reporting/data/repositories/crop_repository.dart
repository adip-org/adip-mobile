import 'dart:typed_data';

import '../models/crop_models.dart';

/// Contract for crop reporting service (port 3002).
abstract class CropRepository {
  Future<LookupPage> listAdminAreas({String? cursor, int limit = 20});

  Future<List<AssignedLocation>> listAssignedLocations();

  Future<LookupPage> listCrops({String? cursor, int limit = 20});

  Future<CropCase> createCase(CaseInput input, {String? idempotencyKey});

  Future<CropCase> updateCase(String caseId, CaseInput input);

  /// CR-007: edit only the symptoms (PATCH). 409 once a worker has opened
  /// the referral or replied.
  Future<CropCase> updateSymptoms(String caseId, String symptoms);

  /// CR-007: delete the report. 409 once a worker has opened the
  /// referral or replied.
  Future<void> deleteCase(String caseId);

  Future<CropCase> uploadPhoto(
    String caseId,
    PhotoSelection photo,
    String idempotencyKey,
  );

  Future<CasePage> listCases({String? cursor, int limit = 20});

  Future<CropCase> getCase(String caseId);

  Future<CropCase> referCase(String caseId, String idempotencyKey);

  Future<Uint8List> fetchPhotoBytes(String caseId, String photoId);
}
