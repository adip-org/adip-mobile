import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../exceptions/camera_exception.dart';
import '../interfaces/camera_provider.dart';
import '../models/camera_device.dart';
import '../models/camera_status.dart';
import '../models/captured_image.dart';
import '../providers/camera_provider_factory.dart';

/// Main application abstraction for camera hardware operations.
/// Consumes an injected [CameraProvider] without knowing platform specifics.
class CameraHardwareService {
  CameraHardwareService({CameraProvider? provider})
    : _provider = provider ?? CameraProviderFactory.create();

  final CameraProvider _provider;
  List<CameraDevice> _cameras = const [];

  CameraStatus get status => _provider.status;

  Stream<CameraStatus> get statusStream => _provider.statusStream;

  CameraDevice? get activeCamera => _provider.activeCamera;

  List<CameraDevice> get cameras => List.unmodifiable(_cameras);

  bool get canSwitchCamera => _cameras.length > 1;

  Future<CameraPermissionStatus> checkAndRequestPermission() =>
      _provider.checkAndRequestPermission();

  Future<List<CameraDevice>> enumerateCameras() async {
    _cameras = await _provider.enumerateCameras();
    return _cameras;
  }

  /// Requests permission if needed, enumerates available cameras, and
  /// initializes the selected (or default) camera.
  Future<void> initialize([CameraDevice? device]) async {
    final permission = await _provider.checkAndRequestPermission();
    if (permission == CameraPermissionStatus.denied ||
        permission == CameraPermissionStatus.permanentlyDenied ||
        permission == CameraPermissionStatus.restricted) {
      throw const CameraHardwareException(
        CameraErrorCode.permissionDenied,
        'Camera permission was not granted.',
      );
    }
    _cameras = await _provider.enumerateCameras();
    await _provider.initialize(device);
  }

  Future<void> switchCamera(CameraDevice device) =>
      _provider.switchCamera(device);

  /// Cycles to the next available camera when multiple cameras exist.
  Future<void> switchToNextCamera() async {
    if (_cameras.length <= 1) return;
    final current = _provider.activeCamera;
    final currentIndex = current == null
        ? -1
        : _cameras.indexWhere((c) => c.id == current.id);
    final nextIndex = (currentIndex + 1) % _cameras.length;
    await _provider.switchCamera(_cameras[nextIndex]);
  }

  Future<CapturedImage> captureImage() => _provider.captureImage();

  Widget buildPreview(BuildContext context) => _provider.buildPreview(context);

  Future<void> dispose() => _provider.dispose();
}

/// Riverpod provider for creating a scoped [CameraHardwareService].
final cameraHardwareServiceProvider =
    Provider.autoDispose<CameraHardwareService>((ref) {
      final service = CameraHardwareService();
      ref.onDispose(service.dispose);
      return service;
    });
