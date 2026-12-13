import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';

/// Selectable card with a radio mark (A02 account type). Whole card is the tap target.
class FwChoiceCard extends StatelessWidget {
  const FwChoiceCard({
    super.key,
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
    this.note,
  });

  final String title;
  final String body;
  final String? note;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: title,
      child: Material(
        color: selected ? FwColors.fieldTint : FwColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: FwRadius.controlAll,
          side: BorderSide(
            color: selected ? FwColors.field : FwColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: FwRadius.controlAll,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(FwSpacing.s4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: text.titleMedium?.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: FwSpacing.s1),
                      Text(body, style: text.bodySmall),
                      if (note != null) ...[
                        const SizedBox(height: FwSpacing.s1),
                        Text(
                          note!,
                          style: text.labelSmall?.copyWith(
                            color: FwColors.field,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: FwSpacing.s3),
                ExcludeSemantics(
                  child: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? FwColors.field : FwColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
