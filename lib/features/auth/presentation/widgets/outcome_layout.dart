import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';

class OutcomeItem {
  const OutcomeItem({
    required this.icon,
    required this.title,
    this.body,
    this.done = false,
  });

  final IconData icon;
  final String title;
  final String? body;

  /// Shows the step as completed (A05 "Details sent").
  final bool done;
}

/// Shared layout for A04 (account ready) and A05 (waiting for approval):
/// status icon, title, subtitle, a card of next steps, one primary action.
class OutcomeLayout extends StatelessWidget {
  const OutcomeLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.sectionTitle,
    required this.items,
    required this.actionLabel,
    required this.onAction,
    this.note,
    this.actionKey,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String sectionTitle;
  final List<OutcomeItem> items;
  final String? note;
  final String actionLabel;
  final VoidCallback onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(FwSpacing.page),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - FwSpacing.s8,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: FwSpacing.s8),
                    Center(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: FwColors.fieldTint,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(FwSpacing.s5),
                          child: Icon(icon, size: 40, color: FwColors.field),
                        ),
                      ),
                    ),
                    const SizedBox(height: FwSpacing.s5),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    ),
                    const SizedBox(height: FwSpacing.s1),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: FwSpacing.s6),
                    Text(sectionTitle, style: text.titleMedium),
                    const SizedBox(height: FwSpacing.s2),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: FwColors.surface,
                        borderRadius: FwRadius.cardAll,
                      ),
                      child: Column(
                        children: [
                          for (final (i, item) in items.indexed) ...[
                            if (i > 0)
                              const Divider(height: 1, color: FwColors.line),
                            ListTile(
                              minTileHeight: 56,
                              leading: Icon(
                                item.done ? Icons.check_circle : item.icon,
                                color: item.done
                                    ? FwColors.field
                                    : FwColors.inkMuted,
                              ),
                              title: Text(item.title, style: text.bodyLarge),
                              subtitle: item.body == null
                                  ? null
                                  : Text(item.body!, style: text.bodySmall),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (note != null) ...[
                      const SizedBox(height: FwSpacing.s3),
                      Text(
                        note!,
                        style: text.bodySmall?.copyWith(
                          color: FwColors.inkSoft,
                        ),
                      ),
                    ],
                    const Spacer(),
                    const SizedBox(height: FwSpacing.s6),
                    FilledButton(
                      key: actionKey,
                      onPressed: onAction,
                      child: Text(actionLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
