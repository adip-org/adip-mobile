import 'package:material_ui/material_ui.dart';

import '../../../app/theme/fw_colors.dart';
import '../models/camera_status.dart';
import '../services/camera_hardware_service.dart';

/// Reusable cross-platform camera preview widget backed by
/// [CameraHardwareService].
class CameraPreview extends StatelessWidget {
  const CameraPreview({
    super.key,
    required this.service,
    this.loadingBuilder,
    this.errorBuilder,
  });

  final CameraHardwareService service;
  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CameraStatus>(
      stream: service.statusStream,
      initialData: service.status,
      builder: (context, snapshot) {
        final status = snapshot.data ?? service.status;
        return switch (status) {
          CameraStatus.ready || CameraStatus.capturing => ClipRect(
            child: service.buildPreview(context),
          ),
          CameraStatus.error =>
            errorBuilder?.call(context) ??
                const Center(
                  child: Icon(
                    Icons.videocam_off_outlined,
                    color: FwColors.mist,
                    size: 48,
                  ),
                ),
          CameraStatus.uninitialized ||
          CameraStatus.initializing ||
          CameraStatus.disposed =>
            loadingBuilder?.call(context) ??
                const Center(
                  child: CircularProgressIndicator(color: FwColors.sprout),
                ),
        };
      },
    );
  }
}
