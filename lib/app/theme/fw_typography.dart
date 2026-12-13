import 'package:material_ui/material_ui.dart';

import 'fw_colors.dart';

/// Type roles (docs/DESIGN.md → Typography). Sizes in sp so they follow the
/// phone's font-size setting. Outfit 400/500/600 is bundled in assets/fonts
/// (SIL OFL 1.1); Noto Sans Ethiopic is the future fallback for Amharic.
abstract final class FwTypography {
  static const family = 'Outfit';
  static const fallback = ['Noto Sans Ethiopic', 'Roboto', 'sans-serif'];

  static TextTheme textTheme() {
    TextStyle s(double size, FontWeight weight, double height, Color color) =>
        TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          fontWeight: weight,
          height: height,
          color: color,
        );

    return TextTheme(
      displaySmall: s(32, FontWeight.w500, 1.07, FwColors.forest),
      headlineMedium: s(28, FontWeight.w500, 1.10, FwColors.forest),
      headlineSmall: s(26, FontWeight.w500, 1.15, FwColors.forest),
      titleLarge: s(22, FontWeight.w500, 1.21, FwColors.forest),
      titleMedium: s(18, FontWeight.w500, 1.30, FwColors.forest),
      bodyLarge: s(16, FontWeight.w400, 1.50, FwColors.forest),
      bodyMedium: s(15, FontWeight.w400, 1.47, FwColors.inkMuted),
      bodySmall: s(13, FontWeight.w400, 1.38, FwColors.inkMuted),
      labelLarge: s(16, FontWeight.w500, 1.50, FwColors.forest),
      labelMedium: s(13, FontWeight.w500, 1.38, FwColors.inkMuted),
      labelSmall: s(12, FontWeight.w500, 1.33, FwColors.inkMuted),
    );
  }

  /// Wordmark ("FarmWise"): the only 600 weight.
  static const wordmark = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 1.15,
  );
}
