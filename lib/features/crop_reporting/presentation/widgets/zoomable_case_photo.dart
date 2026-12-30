import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/crop_models.dart';
import 'case_photo_image.dart';

/// Full-screen zoomable view of a case photo (D11, no new package).
///
/// Pinch / double-tap zoom via [InteractiveViewer]; the protected photo
/// bytes still come from [CasePhotoImage], so no storage URL is exposed.
class ZoomableCasePhoto extends StatelessWidget {
  const ZoomableCasePhoto({super.key, required this.cropCase});

  final CropCase cropCase;

  static const Key viewerKey = Key('case-photo-zoom-viewer');
  static const Key closeKey = Key('case-photo-zoom-close');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: FwColors.forest,
      appBar: AppBar(
        backgroundColor: FwColors.forest,
        foregroundColor: FwColors.surface,
        title: Text(l10n.f04PhotoZoom),
        leading: IconButton(
          key: closeKey,
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: InteractiveViewer(
                key: viewerKey,
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: CasePhotoImage(
                    cropCase: cropCase,
                    fit: BoxFit.contain,
                    cacheWidth: 1600,
                    showIconWhileLoading: true,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(FwSpacing.page),
              child: Text(
                l10n.f04PhotoZoomHint,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: FwColors.mist),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens [ZoomableCasePhoto] as a full-screen route.
Future<void> showCasePhotoZoom(BuildContext context, CropCase cropCase) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => ZoomableCasePhoto(cropCase: cropCase),
    ),
  );
}
