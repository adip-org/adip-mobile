import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/camera_hardware/camera_hardware.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/crop_models.dart';

/// In-app camera capture modal for F02 New crop report, consuming the
/// platform-independent [CameraHardwareService] and [CameraPreview].
class CropCameraCaptureDialog extends ConsumerStatefulWidget {
  const CropCameraCaptureDialog({super.key});

  @override
  ConsumerState<CropCameraCaptureDialog> createState() =>
      _CropCameraCaptureDialogState();
}

class _CropCameraCaptureDialogState
    extends ConsumerState<CropCameraCaptureDialog> {
  late final CameraHardwareService _camera;
  String? _errorMessage;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _camera = ref.read(cameraHardwareServiceProvider);
    Future.microtask(_initCamera);
  }

  Future<void> _initCamera() async {
    setState(() => _errorMessage = null);
    try {
      await _camera.initialize();
      if (mounted) setState(() {});
    } on CameraHardwareException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message);
      }
    }
  }

  Future<void> _capture() async {
    if (_capturing) return;
    setState(() {
      _capturing = true;
      _errorMessage = null;
    });
    try {
      final image = await _camera.captureImage();
      final mime = PhotoSelection.detectMime(image.bytes) ?? image.mimeType;
      if (mounted) {
        Navigator.of(context).pop(
          PhotoSelection(
            bytes: image.bytes,
            fileName: image.fileName,
            mimeType: mime,
          ),
        );
      }
    } on CameraHardwareException catch (e) {
      if (mounted) {
        setState(() {
          _capturing = false;
          _errorMessage = e.message;
        });
      }
    }
  }

  Future<void> _switchCamera() async {
    try {
      await _camera.switchToNextCamera();
      if (mounted) setState(() {});
    } on CameraHardwareException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep autoDispose provider alive for the lifetime of this dialog.
    ref.watch(cameraHardwareServiceProvider);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: FwColors.forest,
      appBar: AppBar(
        backgroundColor: FwColors.forest,
        foregroundColor: FwColors.surface,
        title: Text(l10n.f02TakePhoto),
        actions: [
          if (_camera.canSwitchCamera)
            IconButton(
              tooltip: l10n.f02SwitchCamera,
              onPressed: _capturing ? null : _switchCamera,
              icon: const Icon(Icons.cameraswitch_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(FwSpacing.page),
                child: ClipRRect(
                  borderRadius: FwRadius.cardAll,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: FwColors.forestRaised,
                    ),
                    child: _errorMessage != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(FwSpacing.s4),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.videocam_off_outlined,
                                    color: FwColors.mist,
                                    size: 48,
                                  ),
                                  const SizedBox(height: FwSpacing.s3),
                                  Text(
                                    _errorMessage!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: FwColors.mist),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: FwSpacing.s4),
                                  OutlinedButton(
                                    onPressed: _initCamera,
                                    child: Text(l10n.f01Retry),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : CameraPreview(service: _camera),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FwSpacing.page,
                FwSpacing.s2,
                FwSpacing.page,
                FwSpacing.s5,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                      _errorMessage != null ||
                          _capturing ||
                          _camera.status != CameraStatus.ready
                      ? null
                      : _capture,
                  icon: _capturing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: FwColors.surface,
                          ),
                        )
                      : const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.f02TakePhoto),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
