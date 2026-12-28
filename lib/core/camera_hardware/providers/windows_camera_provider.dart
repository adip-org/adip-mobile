import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../exceptions/camera_exception.dart';
import '../interfaces/camera_provider.dart';
import '../models/camera_device.dart';
import '../models/camera_status.dart';
import '../models/captured_image.dart';

/// Windows implementation of [CameraProvider] backed by `camera_windows`
/// through [CameraPlatform.instance].
class WindowsCameraProvider implements CameraProvider {
  WindowsCameraProvider({CameraPlatform? plugin})
    : _plugin = plugin ?? CameraPlatform.instance;

  final CameraPlatform _plugin;
  final _statusController = StreamController<CameraStatus>.broadcast();
  final _previewKey = GlobalKey();

  CameraStatus _status = CameraStatus.uninitialized;
  CameraDevice? _activeCamera;
  int? _cameraId;
  List<CameraDescription> _descriptions = const [];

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
      await _plugin.availableCameras();
      return CameraPermissionStatus.granted;
    } on PlatformException catch (e) {
      if (e.code.toLowerCase().contains('denied') ||
          e.code.toLowerCase().contains('permission')) {
        return CameraPermissionStatus.denied;
      }
      return CameraPermissionStatus.unknown;
    } catch (_) {
      return CameraPermissionStatus.unknown;
    }
  }

  @override
  Future<List<CameraDevice>> enumerateCameras() async {
    try {
      _descriptions = await _plugin.availableCameras();
      return _descriptions.map(_toDevice).toList(growable: false);
    } on PlatformException catch (e) {
      throw CameraHardwareException(
        CameraErrorCode.initializationFailed,
        e.message ?? 'Failed to enumerate Windows cameras.',
        cause: e,
      );
    } catch (e) {
      throw CameraHardwareException(
        CameraErrorCode.unknown,
        'Failed to enumerate Windows cameras.',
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
        _descriptions = await _plugin.availableCameras();
      }
      if (_descriptions.isEmpty) {
        _setStatus(CameraStatus.error);
        throw const CameraHardwareException(
          CameraErrorCode.noCameraAvailable,
          'No camera found on this Windows device.',
        );
      }

      final target = device == null
          ? _descriptions.first
          : _descriptions.firstWhere(
              (d) => d.name == device.id,
              orElse: () => _descriptions.first,
            );

      await _disposeActiveCamera();
      final id = await _plugin.createCameraWithSettings(
        target,
        const MediaSettings(
          resolutionPreset: ResolutionPreset.high,
          enableAudio: false,
        ),
      );
      await _plugin.initializeCamera(id);
      _cameraId = id;
      _activeCamera = _toDevice(target);
      _setStatus(CameraStatus.ready);
    } on CameraHardwareException {
      _setStatus(CameraStatus.error);
      rethrow;
    } on PlatformException catch (e) {
      _setStatus(CameraStatus.error);
      final denied =
          e.code.toLowerCase().contains('denied') ||
          e.code.toLowerCase().contains('permission');
      throw CameraHardwareException(
        denied
            ? CameraErrorCode.permissionDenied
            : CameraErrorCode.initializationFailed,
        e.message ?? 'Failed to initialize Windows camera.',
        cause: e,
      );
    } catch (e) {
      _setStatus(CameraStatus.error);
      throw CameraHardwareException(
        CameraErrorCode.initializationFailed,
        'Failed to initialize Windows camera.',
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
        'Failed to switch Windows camera.',
        cause: e,
      );
    }
  }

  @override
  Future<CapturedImage> captureImage() async {
    final id = _cameraId;
    if (id == null || _status != CameraStatus.ready) {
      throw const CameraHardwareException(
        CameraErrorCode.notInitialized,
        'Windows camera is not ready for capture.',
      );
    }
    _setStatus(CameraStatus.capturing);
    try {
      final file = await _plugin.takePicture(id);
      final bytes = await file.readAsBytes();
      _setStatus(CameraStatus.ready);
      return CapturedImage(
        bytes: bytes,
        fileName: file.name.isNotEmpty ? file.name : 'windows_capture.jpg',
        mimeType: 'image/jpeg',
        deviceId: _activeCamera?.id,
      );
    } on PlatformException catch (e) {
      // camera_windows throws "Failed to get capture path for picture" if the
      // Windows Pictures known folder is unavailable or redirected. Fall back
      // to capturing the current live preview frame as PNG.
      final fallback = await _capturePreviewFrame();
      if (fallback != null) {
        _setStatus(CameraStatus.ready);
        return fallback;
      }
      _setStatus(CameraStatus.ready);
      throw CameraHardwareException(
        CameraErrorCode.captureFailed,
        e.message ?? 'Failed to capture image on Windows.',
        cause: e,
      );
    } catch (e) {
      _setStatus(CameraStatus.ready);
      throw CameraHardwareException(
        CameraErrorCode.captureFailed,
        'Failed to capture image on Windows.',
        cause: e,
      );
    }
  }

  Future<CapturedImage?> _capturePreviewFrame() async {
    final boundary =
        _previewKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final maxEdge = boundary.size.longestSide;
    final ratio = maxEdge > 1600 ? 1600 / maxEdge : 1.0;
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return null;
      return CapturedImage(
        bytes: data.buffer.asUint8List(),
        fileName: 'windows_capture.png',
        mimeType: 'image/png',
        deviceId: _activeCamera?.id,
      );
    } finally {
      image.dispose();
    }
  }

  @override
  Widget buildPreview(BuildContext context) {
    final id = _cameraId;
    if (id == null || _status == CameraStatus.uninitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return RepaintBoundary(key: _previewKey, child: _plugin.buildPreview(id));
  }

  @override
  Future<void> dispose() async {
    await _disposeActiveCamera();
    _setStatus(CameraStatus.disposed);
    await _statusController.close();
  }

  Future<void> _disposeActiveCamera() async {
    final id = _cameraId;
    _cameraId = null;
    if (id != null) {
      await _plugin.dispose(id);
    }
  }

  CameraDevice _toDevice(CameraDescription d) => CameraDevice(
    id: d.name,
    name: d.name,
    lensFacing: switch (d.lensDirection) {
      CameraLensDirection.back => CameraLensFacing.back,
      CameraLensDirection.front => CameraLensFacing.front,
      CameraLensDirection.external => CameraLensFacing.external,
    },
    sensorOrientation: d.sensorOrientation,
  );
}
