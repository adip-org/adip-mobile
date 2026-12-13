/// Typed error codes for the platform-independent camera hardware API.
enum CameraErrorCode {
  unsupportedPlatform,
  permissionDenied,
  noCameraAvailable,
  notInitialized,
  initializationFailed,
  captureFailed,
  switchFailed,
  disposed,
  unknown,
}

/// Domain exception thrown by [CameraProvider] and [CameraHardwareService].
class CameraHardwareException implements Exception {
  const CameraHardwareException(
    this.code,
    this.message, {
    this.cause,
  });

  final CameraErrorCode code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'CameraHardwareException($code): $message';
}
