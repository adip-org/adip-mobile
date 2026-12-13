import 'dart:convert';
import 'dart:typed_data';

import 'models/crop_models.dart';

enum PhotoPickSource { camera, gallery }

/// Abstraction for picking/capturing a photo without coupling screens to a
/// specific plugin.
abstract class PhotoPickerService {
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source);
}

/// Synthetic/demo photo picker used when running with `USE_MOCKS=true` or as a
/// fallback when no native picker plugin is registered.
class SyntheticPhotoPickerService implements PhotoPickerService {
  // Valid 1x1 PNG bytes.
  static final Uint8List _demoPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );

  @override
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source) async {
    return PhotoSelection(
      bytes: _demoPng,
      fileName: source == PhotoPickSource.camera
          ? 'crop_camera.png'
          : 'crop_gallery.png',
      mimeType: 'image/png',
    );
  }
}
