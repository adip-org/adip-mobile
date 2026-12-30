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

  test('edit and delete a report before a worker reply (CR-007)', () async {
    final repo = FakeCropRepository();
    final created = await repo.createCase(
      const CaseInput(
        cropId: '00000000-0000-4000-8000-000000000101',
        symptoms: 'Yellow spots',
        woredaId: '00000000-0000-4000-8000-000000000011',
      ),
      idempotencyKey: 'case-mock-edit',
    );
    expect(created.canEditOrDelete, isTrue);

    final edited = await repo.updateSymptoms(created.id, '  Brown spots  ');
    expect(edited.symptoms, 'Brown spots');
    expect((await repo.getCase(created.id)).symptoms, 'Brown spots');

    await repo.deleteCase(created.id);
    await expectLater(
      repo.getCase(created.id),
      throwsA(
        isA<AppFailure>().having((e) => e.kind, 'kind', FailureKind.notFound),
      ),
    );
    final page = await repo.listCases();
    expect(page.items.where((c) => c.id == created.id), isEmpty);
  });

  test('answered fixture cannot be edited or deleted (CR-007)', () async {
    final repo = FakeCropRepository();
    final answered = (await repo.listCases()).items.firstWhere(
      (c) => c.status == CaseStatus.answered,
    );
    expect(answered.canEditOrDelete, isFalse);
    await expectLater(
      repo.updateSymptoms(answered.id, 'Changed'),
      throwsA(
        isA<AppFailure>().having((e) => e.kind, 'kind', FailureKind.conflict),
      ),
    );
    await expectLater(
      repo.deleteCase(answered.id),
      throwsA(
        isA<AppFailure>().having((e) => e.kind, 'kind', FailureKind.conflict),
      ),
    );
  });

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
        isA<AppFailure>().having((e) => e.kind, 'kind', FailureKind.conflict),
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

  test('photo_requested status parses and needs a clearer photo', () {
    expect(CaseStatus.fromWire('photo_requested'), CaseStatus.photoRequested);
  });

  test(
    'FakeCropRepository accepts a clearer photo and re-refers the case',
    () async {
      final repo = FakeCropRepository();
      final page = await repo.listCases();
      final requested = page.items.firstWhere((c) => c.needsClearerPhoto);
      expect(requested.workerReply?.action, ReplyAction.requestClearerPhoto);

      final photo = PhotoSelection(
        bytes: Uint8List.fromList([137, 80, 78, 71, 1]),
        fileName: 'leaf-clear.png',
        mimeType: 'image/png',
      );
      final updated = await repo.uploadPhoto(
        requested.id,
        photo,
        'resubmit-key-1',
      );
      expect(updated.status, CaseStatus.referred);
      expect(updated.photoId, isNot(requested.photoId));
      expect(updated.needsClearerPhoto, isFalse);

      // Same idempotency key replays instead of uploading again.
      final replay = await repo.uploadPhoto(
        requested.id,
        photo,
        'resubmit-key-1',
      );
      expect(replay.photoId, updated.photoId);

      expect(updated.photoIds, hasLength(2));

      // Once the request is closed, another photo is an ordinary extra
      // photo (CR-013): accepted, and the case keeps its status and result.
      final extra = await repo.uploadPhoto(
        requested.id,
        photo,
        'resubmit-key-2',
      );
      expect(extra.photoIds, hasLength(3));
      expect(extra.status, CaseStatus.referred);
      expect(extra.assessment, same(updated.assessment));
    },
  );
}
