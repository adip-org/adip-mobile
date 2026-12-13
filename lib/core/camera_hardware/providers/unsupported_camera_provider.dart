import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../exceptions/camera_exception.dart';
import '../interfaces/camera_provider.dart';
import '../models/camera_device.dart';
import '../models/camera_status.dart';
import '../models/captured_image.dart';

/// Graceful fallback provider for unsupported platforms.
class UnsupportedCameraProvider implements CameraProvider {
  final _statusController = StreamController<CameraStatus>.broadcast();
  CameraStatus _status = CameraStatus.uninitialized;

  @override
  CameraStatus get status => _status;

  @override
  Stream<CameraStatus> get statusStream => _statusController.stream;

  @override
  CameraDevice? get activeCamera => null;

  @override
  Future<CameraPermissionStatus> checkAndRequestPermission() async =>
      CameraPermissionStatus.restricted;

  @override
  Future<List<CameraDevice>> enumerateCameras() async => const [];

  @override
  Future<void> initialize([CameraDevice? device]) async {
    _status = CameraStatus.error;
    if (!_statusController.isClosed) {
      _statusController.add(_status);
    }
    throw const CameraHardwareException(
      CameraErrorCode.unsupportedPlatform,
      'Camera hardware is not supported on this platform.',
    );
  }

  @override
  Future<void> switchCamera(CameraDevice device) async {
    throw const CameraHardwareException(
      CameraErrorCode.unsupportedPlatform,
      'Camera hardware is not supported on this platform.',
    );
  }

  @override
  Future<CapturedImage> captureImage() async {
    throw const CameraHardwareException(
      CameraErrorCode.unsupportedPlatform,
      'Camera hardware is not supported on this platform.',
    );
  }

  @override
  Widget buildPreview(BuildContext context) => const Center(
    child: Icon(Icons.videocam_off_outlined, size: 48),
  );

  @override
  Future<void> dispose() async {
    _status = CameraStatus.disposed;
    await _statusController.close();
  }
}
