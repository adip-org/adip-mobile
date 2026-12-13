import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';

/// The flat FarmWise mark (leaf and sprout, no badge), exported once from the
/// design canvas as a white mask and tinted with a colour token. Sprout on
/// Forest or the field video; Field on light grounds. Decorative only.
class FwLogoMark extends StatelessWidget {
  const FwLogoMark({super.key, required this.size, this.color});

  static const asset = 'assets/brand/fw-mark-white.png';

  final double size;

  /// Defaults to Sprout. Pass a token colour only.
  final Color? color;

  /// The sprouts stick out top-left, so the bounding box centre (108, 116.5)
  /// sits up-left of the shape's area centroid (133, 136) in the design's
  /// 216 x 233 frame. Shift by the difference so the mark looks centred.
  static const _opticalShift = Offset(-25 / 233, -19.5 / 233);

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: FractionalTranslation(
        translation: _opticalShift,
        child: Image.asset(
          asset,
          fit: BoxFit.contain,
          color: color ?? FwColors.sprout,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
