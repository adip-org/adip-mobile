import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';

enum FwBannerTone { danger, info }

/// Inline message (A01-error, A01-expired). Icon + words, never colour alone.
class FwMessageBanner extends StatelessWidget {
  const FwMessageBanner({
    super.key,
    required this.message,
    this.tone = FwBannerTone.danger,
  });

  final String message;
  final FwBannerTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (tone) {
      FwBannerTone.danger => (
        FwColors.dangerTint,
        FwColors.danger,
        Icons.error_outline,
      ),
      FwBannerTone.info => (
        FwColors.fieldTint,
        FwColors.forest,
        Icons.info_outline,
      ),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: bg, borderRadius: FwRadius.controlAll),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: FwSpacing.s3,
          ),
          child: Row(
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(width: FwSpacing.s2),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
