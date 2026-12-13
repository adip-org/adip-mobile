import 'package:flutter/services.dart';

import 'models/crop_models.dart';

enum PhotoPickSource { camera, gallery }

class PhotoPickerUnavailableException implements Exception {
  const PhotoPickerUnavailableException();
}

/// Abstraction for picking/capturing a real JPEG/PNG photo from the device.
abstract class PhotoPickerService {
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source);
}

/// Platform-channel photo picker (`com.farmwise.adip/photo_picker`).
/// Throws [PhotoPickerUnavailableException] if the host platform has no
/// registered picker implementation.
class PlatformPhotoPickerService implements PhotoPickerService {
  static const _channel = MethodChannel('com.farmwise.adip/photo_picker');

  @override
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source) async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'pickPhoto',
        {'source': source.name},
      );
      if (result == null) return null;
      final bytes = result['bytes'];
      final fileName = result['fileName'] as String? ?? 'crop_photo.jpg';
      if (bytes is! Uint8List) return null;
      final mime = PhotoSelection.detectMime(bytes) ?? 'image/jpeg';
      return PhotoSelection(bytes: bytes, fileName: fileName, mimeType: mime);
    } on MissingPluginException {
      throw const PhotoPickerUnavailableException();
    } on PlatformException {
      throw const PhotoPickerUnavailableException();
    }
  }
}
