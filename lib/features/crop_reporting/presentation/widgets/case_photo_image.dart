import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../data/models/crop_models.dart';
import '../providers/crop_providers.dart';

/// Displays the protected binary photo for a [CropCase] without exposing any
/// storage URL.
class CasePhotoImage extends ConsumerWidget {
  CasePhotoImage({
    super.key,
    required CropCase cropCase,
    this.fit = BoxFit.cover,
    this.cacheWidth = 480,
    this.placeholderIconSize = 32,
    this.showIconWhileLoading = false,
  }) : caseId = cropCase.id,
       photoId = cropCase.photoId;

  const CasePhotoImage.byId({
    super.key,
    required this.caseId,
    required this.photoId,
    this.fit = BoxFit.contain,
    this.cacheWidth = 1024,
    this.placeholderIconSize = 32,
    this.showIconWhileLoading = false,
  });

  final String caseId;
  final String? photoId;
  final BoxFit fit;
  final int? cacheWidth;
  final double placeholderIconSize;
  final bool showIconWhileLoading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoId = this.photoId;
    if (photoId == null) {
      return _Placeholder(iconSize: placeholderIconSize);
    }
    final bytesAsync = ref.watch(
      casePhotoProvider((caseId: caseId, photoId: photoId)),
    );
    return bytesAsync.when(
      loading: () => showIconWhileLoading
          ? _Placeholder(iconSize: placeholderIconSize)
          : const DecoratedBox(
              decoration: BoxDecoration(color: FwColors.fieldTint),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
      error: (_, _) => _Placeholder(iconSize: placeholderIconSize),
      data: (bytes) {
        if (bytes == null || bytes.isEmpty) {
          return _Placeholder(iconSize: placeholderIconSize);
        }
        return Image.memory(
          bytes,
          fit: fit,
          cacheWidth: cacheWidth,
          errorBuilder: (_, _, _) =>
              _Placeholder(iconSize: placeholderIconSize),
        );
      },
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.iconSize = 32});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: FwColors.fieldTint),
      child: Center(
        child: Icon(Icons.eco_outlined, color: FwColors.field, size: iconSize),
      ),
    );
  }
}
