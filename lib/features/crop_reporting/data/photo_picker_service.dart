import 'models/crop_models.dart';

export 'photo_picker_service_io.dart'
    if (dart.library.js_interop) 'photo_picker_service_web.dart';

enum PhotoPickSource { camera, gallery }

class PhotoPickerUnavailableException implements Exception {
  const PhotoPickerUnavailableException();
}

/// Abstraction for picking/capturing a real JPEG/PNG photo from the device.
abstract class PhotoPickerService {
  Future<PhotoSelection?> pickPhoto(PhotoPickSource source);
}
