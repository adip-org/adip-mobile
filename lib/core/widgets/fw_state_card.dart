import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';

/// Reusable empty / error state card with optional action button.
class FwStateCard extends StatelessWidget {
  const FwStateCard({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.icon,
    this.isDanger = false,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bg = isDanger ? FwColors.dangerTint : FwColors.surface;
    final border = isDanger ? FwColors.danger.withValues(alpha: 0.25) : FwColors.line;
    final titleColor = isDanger ? FwColors.danger : FwColors.forest;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FwSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: titleColor, size: 22),
                  const SizedBox(width: FwSpacing.s2),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(color: titleColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: FwSpacing.s2),
            Text(body, style: textTheme.bodyMedium),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: FwSpacing.s3),
              OutlinedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
