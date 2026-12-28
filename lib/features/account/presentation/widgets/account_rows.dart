import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';

/// Small section label above an account card ("Profile", "Settings").
class AccountSectionLabel extends StatelessWidget {
  const AccountSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: FwSpacing.s2, bottom: FwSpacing.s2),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: FwColors.inkSoft),
      ),
    ),
  );
}

/// White bordered card holding [AccountRow]s separated by hairlines (F06 / E05).
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FwColors.surface,
        borderRadius: BorderRadius.circular(FwRadius.group),
        border: Border.all(color: FwColors.line),
      ),
      padding: const EdgeInsets.symmetric(vertical: FwSpacing.s1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                indent: FwSpacing.s4,
                endIndent: FwSpacing.s4,
                color: FwColors.line,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// One labelled value in an [AccountCard]: icon, small label, value, and a
/// chevron when [onTap] is set. At least 56dp tall.
class AccountRow extends StatelessWidget {
  const AccountRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.valueMuted = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  /// Shows the value in the soft metadata colour (e.g. "Not set yet").
  final bool valueMuted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FwSpacing.s4,
          vertical: FwSpacing.s2,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: FwColors.field),
            const SizedBox(width: FwSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: text.labelSmall?.copyWith(
                      color: FwColors.inkSoft,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    value,
                    style: text.bodyMedium?.copyWith(
                      color: valueMuted ? FwColors.inkSoft : FwColors.forest,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: FwSpacing.s2),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: FwColors.inkSoft,
              ),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) {
      return MergeSemantics(child: row);
    }
    return Semantics(
      button: true,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}
