import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:adip_mobile/core/camera_hardware/camera_hardware.dart';

class _StubCameraProvider implements CameraProvider {
  _StubCameraProvider({this.permission = CameraPermissionStatus.granted});

  final CameraPermissionStatus permission;
  final List<CameraDevice> devices = const [
    CameraDevice(
      id: 'cam-back',
      name: 'Back Camera',
      lensFacing: CameraLensFacing.back,
    ),
    CameraDevice(
      id: 'cam-front',
      name: 'Front Camera',
      lensFacing: CameraLensFacing.front,
    ),
  ];
  final _controller = StreamController<CameraStatus>.broadcast();

  CameraStatus _status = CameraStatus.uninitialized;
  CameraDevice? _active;
  bool disposed = false;

  @override
  CameraStatus get status => _status;

  @override
  Stream<CameraStatus> get statusStream => _controller.stream;

  @override
  CameraDevice? get activeCamera => _active;

  @override
  Future<CameraPermissionStatus> checkAndRequestPermission() async =>
      permission;

  @override
  Future<List<CameraDevice>> enumerateCameras() async => devices;

  @override
  Future<void> initialize([CameraDevice? device]) async {
    _status = CameraStatus.initializing;
    _controller.add(_status);
    _active = device ?? devices.first;
    _status = CameraStatus.ready;
    _controller.add(_status);
  }

  @override
  Future<void> switchCamera(CameraDevice device) async {
    _active = device;
  }

  @override
  Future<CapturedImage> captureImage() async {
    return CapturedImage(
      bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
      fileName: 'test.jpg',
      mimeType: 'image/jpeg',
      deviceId: _active?.id,
    );
  }

  @override
  Widget buildPreview(BuildContext context) =>
      const Text('Live Preview', key: Key('stub-preview'));

  @override
  Future<void> dispose() async {
    disposed = true;
    _status = CameraStatus.disposed;
    await _controller.close();
  }
}

void main() {
  test(
    'CameraHardwareService initializes, switches, captures, and disposes',
    () async {
      final provider = _StubCameraProvider();
      final service = CameraHardwareService(provider: provider);

      await service.initialize();
      expect(service.status, CameraStatus.ready);
      expect(service.activeCamera?.id, 'cam-back');
      expect(service.canSwitchCamera, isTrue);

      await service.switchToNextCamera();
      expect(service.activeCamera?.id, 'cam-front');

      final image = await service.captureImage();
      expect(image.deviceId, 'cam-front');
      expect(image.mimeType, 'image/jpeg');

      await service.dispose();
      expect(provider.disposed, isTrue);
    },
  );

  test('CameraHardwareService throws permissionDenied when denied', () async {
    final provider = _StubCameraProvider(
      permission: CameraPermissionStatus.denied,
    );
    final service = CameraHardwareService(provider: provider);

    await expectLater(
      service.initialize(),
      throwsA(
        isA<CameraHardwareException>().having(
          (e) => e.code,
          'code',
          CameraErrorCode.permissionDenied,
        ),
      ),
    );
  });

  test('UnsupportedCameraProvider fails gracefully', () async {
    final provider = UnsupportedCameraProvider();
    expect(
      await provider.checkAndRequestPermission(),
      CameraPermissionStatus.restricted,
    );
    expect(await provider.enumerateCameras(), isEmpty);
    await expectLater(
      provider.initialize(),
      throwsA(
        isA<CameraHardwareException>().having(
          (e) => e.code,
          'code',
          CameraErrorCode.unsupportedPlatform,
        ),
      ),
    );
    await provider.dispose();
  });

  testWidgets('CameraPreview renders live preview when ready', (tester) async {
    final provider = _StubCameraProvider();
    final service = CameraHardwareService(provider: provider);
    await service.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CameraPreview(service: service)),
      ),
    );

    expect(find.byKey(const Key('stub-preview')), findsOneWidget);
    await service.dispose();
  });
}
