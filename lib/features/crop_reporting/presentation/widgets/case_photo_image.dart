import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../data/models/crop_models.dart';
import '../providers/crop_providers.dart';

/// Displays the protected binary photo for a [CropCase] without exposing any
/// storage URL.
class CasePhotoImage extends ConsumerWidget {
  const CasePhotoImage({
    super.key,
    required this.cropCase,
    this.fit = BoxFit.cover,
    this.cacheWidth = 480,
  });

  final CropCase cropCase;
  final BoxFit fit;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoId = cropCase.photoId;
    if (photoId == null) {
      return _Placeholder();
    }
    final bytesAsync = ref.watch(
      casePhotoProvider((caseId: cropCase.id, photoId: photoId)),
    );
    return bytesAsync.when(
      loading: () => DecoratedBox(
        decoration: const BoxDecoration(color: FwColors.fieldTint),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (_, _) => _Placeholder(),
      data: (bytes) {
        if (bytes == null || bytes.isEmpty) return _Placeholder();
        return Image.memory(
          bytes,
          fit: fit,
          cacheWidth: cacheWidth,
          errorBuilder: (_, _, _) => _Placeholder(),
        );
      },
    );
  }
}

class _Placeholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: FwColors.fieldTint),
      child: const Center(
        child: Icon(Icons.eco_outlined, color: FwColors.field, size: 32),
      ),
    );
  }
}
