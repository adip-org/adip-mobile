import 'dart:typed_data';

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
}
