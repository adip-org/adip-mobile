enum CameraLensFacing { back, front, external, unknown }

/// Platform-independent camera descriptor.
class CameraDevice {
  const CameraDevice({
    required this.id,
    required this.name,
    required this.lensFacing,
    this.sensorOrientation = 0,
  });

  final String id;
  final String name;
  final CameraLensFacing lensFacing;
  final int sensorOrientation;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CameraDevice && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
