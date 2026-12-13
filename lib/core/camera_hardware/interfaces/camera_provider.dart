import 'package:material_ui/material_ui.dart';

import '../models/camera_device.dart';
import '../models/camera_status.dart';
import '../models/captured_image.dart';

/// Platform-independent camera hardware contract (similar to a payment provider
/// interface). All platform-specific SDK calls stay inside concrete providers.
abstract interface class CameraProvider {
  CameraStatus get status;

  Stream<CameraStatus> get statusStream;

  CameraDevice? get activeCamera;

  Future<CameraPermissionStatus> checkAndRequestPermission();

  Future<List<CameraDevice>> enumerateCameras();

  Future<void> initialize([CameraDevice? device]);

  Future<void> switchCamera(CameraDevice device);

  Future<CapturedImage> captureImage();

  Widget buildPreview(BuildContext context);

  Future<void> dispose();
}
