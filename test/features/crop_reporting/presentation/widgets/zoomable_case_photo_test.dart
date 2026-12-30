import 'dart:convert';
import 'dart:typed_data';

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/widgets/zoomable_case_photo.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final pixelBytes = Uint8List.fromList(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgS8AAAAASUVORK5CYII=',
    ),
  );
  final cropCase = CropCase(
    id: 'case-1',
    cropName: 'Maize',
    symptoms: 'Spots',
    status: CaseStatus.assessed,
    referralPending: false,
    createdAt: DateTime.utc(2026, 12, 29),
    photoId: 'photo-1',
  );

  testWidgets('zoom screen shows an InteractiveViewer capped at 4x', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          casePhotoProvider.overrideWith((ref, _) async => pixelBytes),
        ],
        child: MaterialApp(
          theme: FwTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ZoomableCasePhoto(cropCase: cropCase),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final viewer = tester.widget<InteractiveViewer>(
      find.byKey(ZoomableCasePhoto.viewerKey),
    );
    expect(viewer.minScale, 1);
    expect(viewer.maxScale, 4);
    expect(find.text('Pinch or double-tap to zoom'), findsOneWidget);
    expect(find.byKey(ZoomableCasePhoto.closeKey), findsOneWidget);
  });
}
