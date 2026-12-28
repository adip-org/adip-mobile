import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';
import '../../l10n/app_localizations.dart';

enum ExpertNavTab { home, review, reports }

/// Shared bottom navigation for E01 (Home), E02 (Review), and E04 (Reports)
/// matching docs/DESIGN.md and docs/design/ui-standards.md.
class FwExpertBottomNav extends StatelessWidget {
  const FwExpertBottomNav({
    super.key,
    required this.activeTab,
    required this.onHomeTap,
    required this.onReviewTap,
    required this.onReportsTap,
    this.onAccountTap,
  });

  final ExpertNavTab activeTab;
  final VoidCallback onHomeTap;
  final VoidCallback onReviewTap;
  final VoidCallback onReportsTap;
  final VoidCallback? onAccountTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          FwSpacing.s3,
          FwSpacing.s1,
          FwSpacing.s3,
          FwSpacing.s2,
        ),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: FwColors.surface,
            borderRadius: BorderRadius.circular(FwRadius.sheet),
            border: Border.all(color: FwColors.line),
          ),
          child: Row(
            children: [
              _ExpertNavItem(
                icon: activeTab == ExpertNavTab.home
                    ? Icons.home
                    : Icons.home_outlined,
                label: l10n.navHome,
                selected: activeTab == ExpertNavTab.home,
                onTap: onHomeTap,
              ),
              _ExpertNavItem(
                icon: activeTab == ExpertNavTab.review
                    ? Icons.inbox
                    : Icons.inbox_outlined,
                label: l10n.e02Title,
                selected: activeTab == ExpertNavTab.review,
                onTap: onReviewTap,
              ),
              _ExpertNavItem(
                icon: activeTab == ExpertNavTab.reports
                    ? Icons.bar_chart
                    : Icons.bar_chart_outlined,
                label: l10n.navReports,
                selected: activeTab == ExpertNavTab.reports,
                onTap: onReportsTap,
              ),
              if (onAccountTap != null)
                _ExpertNavItem(
                  icon: Icons.person_outline,
                  label: l10n.navAccount,
                  selected: false,
                  onTap: onAccountTap!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpertNavItem extends StatelessWidget {
  const _ExpertNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? FwColors.field : FwColors.inkMuted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FwRadius.sheet),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: FwSpacing.s1),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
