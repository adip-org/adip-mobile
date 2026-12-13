import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';

enum FwStatusTone { attention, done, danger, pending, neutral }

/// Fully-rounded status pill (docs/DESIGN.md). Always includes words.
class FwStatusPill extends StatelessWidget {
  const FwStatusPill({
    super.key,
    required this.label,
    this.tone = FwStatusTone.neutral,
    this.showSpinner = false,
  });

  final String label;
  final FwStatusTone tone;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      FwStatusTone.attention => (FwColors.sprout, FwColors.forest),
      FwStatusTone.done => (FwColors.fieldTint, FwColors.forest),
      FwStatusTone.danger => (FwColors.dangerTint, FwColors.danger),
      FwStatusTone.pending => (FwColors.forest, FwColors.mist),
      FwStatusTone.neutral => (FwColors.line, FwColors.forest),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(FwRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: FwSpacing.s1),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSpinner) ...[
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: fg,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
