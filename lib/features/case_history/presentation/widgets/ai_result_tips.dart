import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// Static tip categories for a preliminary AI label (D5).
///
/// The AI label is free text from the backend, so matching is by keyword
/// and anything unrecognised falls back to [AiTipKind.generic]. Tips are
/// general, preliminary guidance only: they are shown apart from the
/// expert reply and never replace it.
enum AiTipKind { healthy, blight, rust, wilt, leafSpot, pest, nutrient, generic }

AiTipKind aiTipKindForLabel(String? label) {
  final text = (label ?? '').toLowerCase();
  bool has(List<String> words) => words.any(text.contains);
  if (has(['healthy', 'no disease', 'normal'])) return AiTipKind.healthy;
  if (has(['blight'])) return AiTipKind.blight;
  if (has(['rust'])) return AiTipKind.rust;
  if (has(['wilt'])) return AiTipKind.wilt;
  if (has(['pest', 'insect', 'aphid', 'worm', 'borer', 'mite'])) {
    return AiTipKind.pest;
  }
  if (has(['nutrient', 'deficiency', 'nitrogen', 'chlorosis', 'yellowing'])) {
    return AiTipKind.nutrient;
  }
  if (has(['spot', 'discoloration', 'discolouration', 'lesion', 'mildew', 'mould', 'mold'])) {
    return AiTipKind.leafSpot;
  }
  return AiTipKind.generic;
}

/// Preliminary tips card for the AI feedback tab (owners: Daniel for
/// ai_assessment content, Henok for case_history).
class AiResultTips extends StatelessWidget {
  const AiResultTips({super.key, required this.label});

  final String? label;

  static const Key cardKey = Key('ai-result-tips');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tip = switch (aiTipKindForLabel(label)) {
      AiTipKind.healthy => l10n.f04AiTipHealthy,
      AiTipKind.blight => l10n.f04AiTipBlight,
      AiTipKind.rust => l10n.f04AiTipRust,
      AiTipKind.wilt => l10n.f04AiTipWilt,
      AiTipKind.leafSpot => l10n.f04AiTipLeafSpot,
      AiTipKind.pest => l10n.f04AiTipPest,
      AiTipKind.nutrient => l10n.f04AiTipNutrient,
      AiTipKind.generic => l10n.f04AiTipGeneric,
    };
    return DecoratedBox(
      key: cardKey,
      decoration: BoxDecoration(
        color: FwColors.surface,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: FwColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FwSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  size: FwSpacing.s5,
                  color: FwColors.field,
                ),
                const SizedBox(width: FwSpacing.s2),
                Expanded(
                  child: Text(
                    l10n.f04AiTipsHeading,
                    style: textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: FwSpacing.s2),
            Text(tip, style: textTheme.bodyMedium),
            const SizedBox(height: FwSpacing.s2),
            Text(
              l10n.f04AiTipsNote,
              style: textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}
