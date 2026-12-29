import 'dart:typed_data';

import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/fake_crop_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'FakeCropRepository supports offline case lifecycle and photos',
    () async {
      final repo = FakeCropRepository();
      final crops = await repo.listCrops();
      expect(crops.items, isNotEmpty);

      final locations = await repo.listAssignedLocations();
      expect(locations, isNotEmpty);

      final created = await repo.createCase(
        CaseInput(
          cropId: crops.items.first.id,
          symptoms: 'Yellow spots',
          woredaId: locations.first.woredaId,
        ),
        idempotencyKey: 'case-mock-1',
      );
      expect(created.status, CaseStatus.submitted);

      final uploaded = await repo.uploadPhoto(
        created.id,
        PhotoSelection(
          bytes: Uint8List.fromList([137, 80, 78, 71]),
          fileName: 'leaf.png',
          mimeType: 'image/png',
        ),
        'photo-key-1',
      );
      expect(uploaded.photoId, isNotNull);
      expect(uploaded.status, CaseStatus.assessed);

      final photo = await repo.fetchPhotoBytes(created.id, uploaded.photoId!);
      expect(photo, Uint8List.fromList([137, 80, 78, 71]));

      final referred = await repo.referCase(created.id, 'refer-key-1');
      expect(referred.status, CaseStatus.referred);
    },
  );

  test('multiple photos per case up to 5, AI on first only (CR-013)', () async {
    final repo = FakeCropRepository();
    final created = await repo.createCase(
      const CaseInput(
        cropId: '00000000-0000-4000-8000-000000000101',
        symptoms: 'Spots',
        woredaId: '00000000-0000-4000-8000-000000000011',
      ),
      idempotencyKey: 'case-mock-photos',
    );
    PhotoSelection photo(int n) => PhotoSelection(
      bytes: Uint8List.fromList([137, 80, 78, 71, n]),
      fileName: 'leaf-$n.png',
      mimeType: 'image/png',
    );

    var current = await repo.uploadPhoto(created.id, photo(1), 'photo-1');
    expect(current.photoIds, hasLength(1));
    expect(current.status, CaseStatus.assessed);
    final firstAssessment = current.assessment;

    current = await repo.uploadPhoto(created.id, photo(2), 'photo-2');
    expect(current.photoIds, hasLength(2));
    expect(current.photoId, current.photoIds.last);
    expect(current.assessment, same(firstAssessment));

    // Replaying the same upload key does not add the photo twice.
    final replay = await repo.uploadPhoto(created.id, photo(2), 'photo-2');
    expect(replay.photoIds, hasLength(2));

    for (var n = 3; n <= CropCase.maxPhotos; n++) {
      current = await repo.uploadPhoto(created.id, photo(n), 'photo-$n');
    }
    expect(current.photoIds, hasLength(CropCase.maxPhotos));
    expect(current.canAddPhoto, isFalse);

    await expectLater(
      repo.uploadPhoto(created.id, photo(6), 'photo-6'),
      throwsA(
        isA<AppFailure>().having(
          (e) => e.kind,
          'kind',
          FailureKind.conflict,
        ),
      ),
    );
  });

  test('photoIds falls back to photoId for older payloads (CR-013)', () {
    final parsed = CropCase.fromJson({
      'id': '00000000-0000-4000-8000-000000000021',
      'cropName': 'Maize',
      'symptoms': 'Spots',
      'status': 'assessed',
      'photoId': 'photo-1',
      'referralPending': false,
      'assessment': null,
      'workerReply': null,
      'createdAt': '2026-12-09T09:00:00.000Z',
      'referredAt': null,
    });
    expect(parsed.photoIds, ['photo-1']);
  });
}
