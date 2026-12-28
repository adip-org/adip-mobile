import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';
import '../../l10n/app_localizations.dart';

enum FarmerNavTab { home, cases, alerts, account }

/// Farmer bottom navigation bar with centered "New report" action (F01/F03).
class FwFarmerBottomNav extends StatelessWidget {
  static const unreadDotKey = Key('unread-alerts-dot');

  const FwFarmerBottomNav({
    super.key,
    required this.activeTab,
    required this.onHomeTap,
    required this.onCasesTap,
    required this.onNewReportTap,
    required this.onAlertsTap,
    required this.onAccountTap,
    this.hasUnreadAlerts = false,
  });

  final FarmerNavTab activeTab;
  final VoidCallback onHomeTap;
  final VoidCallback onCasesTap;
  final VoidCallback onNewReportTap;
  final VoidCallback onAlertsTap;
  final VoidCallback onAccountTap;
  final bool hasUnreadAlerts;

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
          FwSpacing.s3,
        ),
        child: SizedBox(
          height: 82,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 68,
                padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s1),
                decoration: BoxDecoration(
                  color: FwColors.surface,
                  borderRadius: BorderRadius.circular(FwRadius.sheet),
                  border: Border.all(color: FwColors.line),
                ),
                child: Row(
                  children: [
                    _NavItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home,
                      label: l10n.navHome,
                      selected: activeTab == FarmerNavTab.home,
                      onTap: onHomeTap,
                    ),
                    _NavItem(
                      icon: Icons.list_alt_outlined,
                      activeIcon: Icons.list_alt,
                      label: l10n.navCases,
                      selected: activeTab == FarmerNavTab.cases,
                      onTap: onCasesTap,
                    ),
                    const SizedBox(width: 68),
                    _NavItem(
                      icon: Icons.notifications_outlined,
                      activeIcon: Icons.notifications,
                      label: l10n.navAlerts,
                      selected: activeTab == FarmerNavTab.alerts,
                      showDot: hasUnreadAlerts,
                      onTap: onAlertsTap,
                    ),
                    _NavItem(
                      icon: Icons.person_outline,
                      activeIcon: Icons.person,
                      label: l10n.navAccount,
                      tooltip: l10n.signOut,
                      selected: activeTab == FarmerNavTab.account,
                      onTap: onAccountTap,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: Semantics(
                  button: true,
                  label: l10n.navNewReport,
                  child: Material(
                    color: FwColors.field,
                    shape: const CircleBorder(
                      side: BorderSide(color: FwColors.mist, width: 5),
                    ),
                    elevation: 0,
                    child: InkWell(
                      onTap: onNewReportTap,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 60,
                        height: 60,
                        child: Icon(
                          Icons.add,
                          color: FwColors.surface,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showDot = false,
    this.tooltip,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showDot;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final color = selected ? FwColors.field : FwColors.inkSoft;
    final content = InkWell(
      onTap: onTap,
      borderRadius: FwRadius.cardAll,
      child: SizedBox(
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? activeIcon : icon, color: color, size: 22),
                if (showDot)
                  const Positioned(
                    right: -2,
                    top: -2,
                    child: SizedBox(
                      key: FwFarmerBottomNav.unreadDotKey,
                      width: 8,
                      height: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: FwColors.sprout,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
    return Expanded(
      child: tooltip != null
          ? Tooltip(message: tooltip!, child: content)
          : content,
    );
  }
}
