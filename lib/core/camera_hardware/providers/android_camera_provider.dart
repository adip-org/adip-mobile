import 'dart:async';

import 'package:camera/camera.dart' as cam;
import 'package:material_ui/material_ui.dart';

import '../exceptions/camera_exception.dart';
import '../interfaces/camera_provider.dart';
import '../models/camera_device.dart';
import '../models/camera_status.dart';
import '../models/captured_image.dart';

/// Android implementation of [CameraProvider] backed by the `camera` package.
class AndroidCameraProvider implements CameraProvider {
  final _statusController = StreamController<CameraStatus>.broadcast();

  CameraStatus _status = CameraStatus.uninitialized;
  CameraDevice? _activeCamera;
  cam.CameraController? _controller;
  List<cam.CameraDescription> _descriptions = const [];

  @override
  CameraStatus get status => _status;

  @override
  Stream<CameraStatus> get statusStream => _statusController.stream;

  @override
  CameraDevice? get activeCamera => _activeCamera;

  void _setStatus(CameraStatus next) {
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  @override
  Future<CameraPermissionStatus> checkAndRequestPermission() async {
    try {
      await cam.availableCameras();
      return CameraPermissionStatus.granted;
    } on cam.CameraException catch (e) {
      return _mapPermissionError(e.code);
    } catch (_) {
      return CameraPermissionStatus.unknown;
    }
  }

  @override
  Future<List<CameraDevice>> enumerateCameras() async {
    try {
      _descriptions = await cam.availableCameras();
      return _descriptions.map(_toDevice).toList(growable: false);
    } on cam.CameraException catch (e) {
      throw _mapCameraException(e, CameraErrorCode.initializationFailed);
    } catch (e) {
      throw CameraHardwareException(
        CameraErrorCode.unknown,
        'Failed to enumerate Android cameras.',
        cause: e,
      );
    }
  }

  @override
  Future<void> initialize([CameraDevice? device]) async {
    if (_status == CameraStatus.disposed) {
      throw const CameraHardwareException(
        CameraErrorCode.disposed,
        'Camera provider has already been disposed.',
      );
    }
    _setStatus(CameraStatus.initializing);
    try {
      if (_descriptions.isEmpty) {
        _descriptions = await cam.availableCameras();
      }
      if (_descriptions.isEmpty) {
        _setStatus(CameraStatus.error);
        throw const CameraHardwareException(
          CameraErrorCode.noCameraAvailable,
          'No camera found on this Android device.',
        );
      }

      final target = device == null
          ? _descriptions.firstWhere(
              (d) => d.lensDirection == cam.CameraLensDirection.back,
              orElse: () => _descriptions.first,
            )
          : _descriptions.firstWhere(
              (d) => d.name == device.id,
              orElse: () => _descriptions.first,
            );

      await _disposeController();
      final controller = cam.CameraController(
        target,
        cam.ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: cam.ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      _controller = controller;
      _activeCamera = _toDevice(target);
      _setStatus(CameraStatus.ready);
    } on CameraHardwareException {
      _setStatus(CameraStatus.error);
      rethrow;
    } on cam.CameraException catch (e) {
      _setStatus(CameraStatus.error);
      throw _mapCameraException(e, CameraErrorCode.initializationFailed);
    } catch (e) {
      _setStatus(CameraStatus.error);
      throw CameraHardwareException(
        CameraErrorCode.initializationFailed,
        'Failed to initialize Android camera.',
        cause: e,
      );
    }
  }

  @override
  Future<void> switchCamera(CameraDevice device) async {
    try {
      await initialize(device);
    } on CameraHardwareException {
      rethrow;
    } catch (e) {
      _setStatus(CameraStatus.error);
      throw CameraHardwareException(
        CameraErrorCode.switchFailed,
        'Failed to switch Android camera.',
        cause: e,
      );
    }
  }

  @override
  Future<CapturedImage> captureImage() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _status != CameraStatus.ready) {
      throw const CameraHardwareException(
        CameraErrorCode.notInitialized,
        'Camera is not ready for capture.',
      );
    }
    _setStatus(CameraStatus.capturing);
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      _setStatus(CameraStatus.ready);
      return CapturedImage(
        bytes: bytes,
        fileName: file.name.isNotEmpty ? file.name : 'crop_capture.jpg',
        mimeType: 'image/jpeg',
        deviceId: _activeCamera?.id,
      );
    } on cam.CameraException catch (e) {
      _setStatus(CameraStatus.ready);
      throw _mapCameraException(e, CameraErrorCode.captureFailed);
    } catch (e) {
      _setStatus(CameraStatus.ready);
      throw CameraHardwareException(
        CameraErrorCode.captureFailed,
        'Failed to capture image on Android.',
        cause: e,
      );
    }
  }

  @override
  Widget buildPreview(BuildContext context) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return cam.CameraPreview(controller);
  }

  @override
  Future<void> dispose() async {
    await _disposeController();
    _setStatus(CameraStatus.disposed);
    await _statusController.close();
  }

  Future<void> _disposeController() async {
    final existing = _controller;
    _controller = null;
    if (existing != null) {
      await existing.dispose();
    }
  }

  CameraDevice _toDevice(cam.CameraDescription d) => CameraDevice(
    id: d.name,
    name: d.name,
    lensFacing: switch (d.lensDirection) {
      cam.CameraLensDirection.back => CameraLensFacing.back,
      cam.CameraLensDirection.front => CameraLensFacing.front,
      cam.CameraLensDirection.external => CameraLensFacing.external,
    },
    sensorOrientation: d.sensorOrientation,
  );

  CameraPermissionStatus _mapPermissionError(String code) => switch (code) {
    'CameraAccessDenied' => CameraPermissionStatus.denied,
    'CameraAccessDeniedWithoutPrompt' =>
      CameraPermissionStatus.permanentlyDenied,
    'CameraAccessRestricted' => CameraPermissionStatus.restricted,
    _ => CameraPermissionStatus.unknown,
  };

  CameraHardwareException _mapCameraException(
    cam.CameraException e,
    CameraErrorCode fallback,
  ) {
    if (e.code == 'CameraAccessDenied' ||
        e.code == 'CameraAccessDeniedWithoutPrompt' ||
        e.code == 'CameraAccessRestricted') {
      return CameraHardwareException(
        CameraErrorCode.permissionDenied,
        e.description ?? 'Camera permission denied.',
        cause: e,
      );
    }
    return CameraHardwareException(
      fallback,
      e.description ?? 'Android camera error (${e.code}).',
      cause: e,
    );
  }
}
