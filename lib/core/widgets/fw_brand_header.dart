import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_spacing.dart';
import 'fw_field_video_background.dart';
import 'fw_brand_lockup.dart';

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
            child: Center(
              child: FwBrandLockup(title: title, tagline: tagline),
            ),
          ),
        ],
      ),
    );
  }
}
