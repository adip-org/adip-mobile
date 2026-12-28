import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';

/// Centered empty or unavailable state matching F03-empty, F04-unavailable,
/// and F05-empty artboards.
class FwCenteredEmptyState extends StatelessWidget {
  const FwCenteredEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.secondaryAction = false,
  });

  final Widget icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;
  final bool secondaryAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FwSpacing.page,
          vertical: FwSpacing.s6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: FwColors.fieldTint,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: IconTheme(
                  data: const IconThemeData(color: FwColors.field, size: 40),
                  child: icon,
                ),
              ),
            ),
            const SizedBox(height: FwSpacing.s4),
            Text(
              title,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: FwSpacing.s2),
            Text(
              body,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: FwSpacing.s5),
              _buildAction(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAction() {
    final style = ButtonStyle(
      minimumSize: WidgetStateProperty.all(const Size(0, 52)),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: FwSpacing.s5),
      ),
    );
    if (secondaryAction) {
      return actionIcon != null
          ? OutlinedButton.icon(
              onPressed: onAction,
              style: style,
              icon: Icon(actionIcon),
              label: Text(actionLabel!),
            )
          : OutlinedButton(
              onPressed: onAction,
              style: style,
              child: Text(actionLabel!),
            );
    }
    return actionIcon != null
        ? FilledButton.icon(
            onPressed: onAction,
            style: style,
            icon: Icon(actionIcon),
            label: Text(actionLabel!),
          )
        : FilledButton(
            onPressed: onAction,
            style: style,
            child: Text(actionLabel!),
          );
  }
}
