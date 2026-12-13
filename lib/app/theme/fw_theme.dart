import 'package:material_ui/material_ui.dart';

import 'fw_colors.dart';
import 'fw_radius.dart';
import 'fw_spacing.dart';
import 'fw_typography.dart';

/// The single FarmWise light theme (Material 3).
abstract final class FwTheme {
  static ThemeData light() {
    final text = FwTypography.textTheme();
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: FwColors.field,
      onPrimary: FwColors.surface,
      secondary: FwColors.field,
      onSecondary: FwColors.surface,
      error: FwColors.danger,
      onError: FwColors.surface,
      surface: FwColors.surface,
      onSurface: FwColors.forest,
      onSurfaceVariant: FwColors.inkMuted,
      outline: FwColors.line,
    );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: FwRadius.controlAll,
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: FwColors.mist,
      textTheme: text,
      fontFamily: FwTypography.family,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FwColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        hintStyle: text.bodyMedium?.copyWith(color: FwColors.inkSoft),
        border: border(FwColors.line),
        enabledBorder: border(FwColors.line),
        focusedBorder: border(FwColors.field, 2),
        errorBorder: border(FwColors.danger),
        focusedErrorBorder: border(FwColors.danger, 2),
        errorStyle: text.bodySmall?.copyWith(color: FwColors.danger),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FwColors.field,
          foregroundColor: FwColors.surface,
          disabledBackgroundColor: FwColors.line,
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s5),
          shape: const RoundedRectangleBorder(
            borderRadius: FwRadius.controlAll,
          ),
          textStyle: text.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FwColors.forest,
          backgroundColor: FwColors.surface,
          side: const BorderSide(color: FwColors.line),
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s4),
          shape: const RoundedRectangleBorder(
            borderRadius: FwRadius.controlAll,
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FwColors.field,
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge?.copyWith(fontSize: 14),
        ),
      ),
      cardTheme: const CardThemeData(
        color: FwColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: FwRadius.cardAll),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FwColors.field,
      ),
    );
  }
}
