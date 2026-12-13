import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';
import '../../app/theme/fw_typography.dart';
import 'fw_field_video_background.dart';
import 'fw_logo_mark.dart';

/// Sign-in / sign-up header: field video, Forest scrim, flat logo mark,
/// wordmark, tagline (A01, A02).
class FwBrandHeader extends StatelessWidget {
  const FwBrandHeader({
    super.key,
    required this.title,
    required this.tagline,
    required this.photoLabel,
    this.height = 290,
  });

  final String title;
  final String tagline;
  final String photoLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FwFieldVideoBackground(semanticLabel: photoLabel),
          Padding(
            padding: const EdgeInsets.only(bottom: FwSpacing.s4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const FwLogoMark(size: 72),
                const SizedBox(height: FwSpacing.s2),
                Text(
                  title,
                  style: FwTypography.wordmark.copyWith(color: FwColors.mist),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: FwSpacing.s2),
                Text(
                  tagline,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: FwColors.mist),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
