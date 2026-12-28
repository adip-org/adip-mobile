import 'package:flutter/foundation.dart';

import '../interfaces/camera_provider.dart';
import 'android_camera_provider.dart';
import 'unsupported_camera_provider.dart';
import 'windows_camera_provider.dart';

/// Dynamically selects the concrete [CameraProvider] for the current platform.
abstract final class CameraProviderFactory {
  static CameraProvider create() {
    if (kIsWeb) {
      return UnsupportedCameraProvider();
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return AndroidCameraProvider();
      case TargetPlatform.windows:
        return WindowsCameraProvider();
      default:
        return UnsupportedCameraProvider();
    }
  }
}
