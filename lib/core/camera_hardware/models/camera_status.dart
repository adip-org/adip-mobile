/// Lifecycle states of a [CameraProvider].
enum CameraStatus {
  uninitialized,
  initializing,
  ready,
  capturing,
  error,
  disposed,
}

/// Platform-independent camera permission state.
enum CameraPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  unknown,
}
