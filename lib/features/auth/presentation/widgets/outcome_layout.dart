import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_hero_layout.dart';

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

/// A04 (account ready) and A05 (waiting for approval): photo hero with a dark
/// status card, title, a card of next steps, one primary action.
class OutcomeLayout extends StatelessWidget {
  const OutcomeLayout({
    super.key,
    required this.image,
    required this.imageLabel,
    required this.cardIcon,
    required this.cardTitle,
    required this.title,
    required this.subtitle,
    required this.sectionTitle,
    required this.items,
    required this.actionLabel,
    required this.onAction,
    this.cardSubtitle,
    this.note,
    this.actionKey,
  });

  final String image;
  final String imageLabel;
  final IconData cardIcon;
  final String cardTitle;
  final String? cardSubtitle;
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
      body: FwHeroLayout(
        heroFraction: 0.26,
        heroMinHeight: 180,
        heroMaxHeight: 240,
        background: FwHeroImage(
          asset: image,
          semanticLabel: imageLabel,
          alignment: const Alignment(0, -0.45),
        ),
        card: FwDarkCard(
          child: FwDarkCardHeader(
            icon: cardIcon,
            title: cardTitle,
            subtitle: cardSubtitle,
          ),
        ),
        title: title,
        body: subtitle,
        content: [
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
                  if (i > 0) const Divider(height: 1, color: FwColors.line),
                  ListTile(
                    minTileHeight: 56,
                    leading: Icon(
                      item.done ? Icons.check_circle : item.icon,
                      color: item.done ? FwColors.field : FwColors.inkMuted,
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
              style: text.bodySmall?.copyWith(color: FwColors.inkSoft),
            ),
          ],
        ],
        actions: [
          FilledButton(
            key: actionKey,
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
