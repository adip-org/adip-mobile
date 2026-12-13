import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';
import '../../app/theme/fw_typography.dart';
import 'fw_logo_mark.dart';

/// Flat logo mark, wordmark and tagline, in Mist on the field video.
class FwBrandLockup extends StatelessWidget {
  const FwBrandLockup({
    super.key,
    required this.title,
    required this.tagline,
    this.markSize = 72,
  });

  final String title;
  final String tagline;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FwLogoMark(size: markSize),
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
    );
  }
}
