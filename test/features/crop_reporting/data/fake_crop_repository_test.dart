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

      // A further replacement is a conflict once the request is closed.
      await expectLater(
        repo.uploadPhoto(requested.id, photo, 'resubmit-key-2'),
        throwsA(
          isA<AppFailure>().having((f) => f.kind, 'kind', FailureKind.conflict),
        ),
      );
    },
  );
}
