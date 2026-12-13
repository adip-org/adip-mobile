import 'dart:typed_data';

/// Captured image bytes + metadata returned by [CameraHardwareService.captureImage].
class CapturedImage {
  const CapturedImage({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
    this.deviceId,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
  final String? deviceId;
}
