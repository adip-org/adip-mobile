import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/report_models.dart';

/// Three flat KPI tiles (Pending, Answered, Avg. reply) shared by E01 and E04.
class ReportSummaryTiles extends StatelessWidget {
  const ReportSummaryTiles({
    super.key,
    required this.summary,
    this.onDark = true,
    this.pendingSubtitle,
    this.answeredSubtitle,
    this.avgSubtitle,
  });

  final ReportSummary? summary;
  final bool onDark;
  final String? pendingSubtitle;
  final String? answeredSubtitle;
  final String? avgSubtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pendingValue = summary == null ? '—' : '${summary!.pending}';
    final answeredValue = summary == null ? '—' : '${summary!.answered}';
    final avgValue = formatReplyDuration(summary?.averageReplySeconds);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _KpiTile(
              label: l10n.e04KpiPending,
              value: pendingValue,
              subtitle: pendingSubtitle ?? l10n.e04WaitingShort,
              accent: true,
              onDark: onDark,
            ),
          ),
          const SizedBox(width: FwSpacing.s2),
          Expanded(
            child: _KpiTile(
              label: l10n.e04KpiAnswered,
              value: answeredValue,
              subtitle: answeredSubtitle ?? l10n.e01ThisPeriod,
              accent: false,
              onDark: onDark,
            ),
          ),
          const SizedBox(width: FwSpacing.s2),
          Expanded(
            child: _KpiTile(
              label: l10n.e04KpiAvgReply,
              value: avgValue,
              subtitle: avgSubtitle ?? l10n.e01AnsweredCases,
              accent: false,
              onDark: onDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
    required this.onDark,
  });

  final String label;
  final String value;
  final String subtitle;
  final bool accent;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final Color bg;
    final Color borderColor;
    final Color labelColor;
    final Color valueColor;
    final Color subtitleColor;

    if (accent) {
      bg = FwColors.sprout;
      borderColor = FwColors.sprout;
      labelColor = FwColors.forest;
      valueColor = FwColors.forest;
      subtitleColor = FwColors.forest;
    } else if (onDark) {
      bg = FwColors.forestRaised;
      borderColor = FwColors.forestLine;
      labelColor = FwColors.mistSoft;
      valueColor = FwColors.mist;
      subtitleColor = FwColors.mistMuted;
    } else {
      bg = FwColors.surface;
      borderColor = FwColors.line;
      labelColor = FwColors.inkMuted;
      valueColor = FwColors.forest;
      subtitleColor = FwColors.inkSoft;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FwSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(color: labelColor),
            ),
            const SizedBox(height: FwSpacing.s1),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: textTheme.displaySmall?.copyWith(
                  color: valueColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: FwSpacing.s1),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: subtitleColor,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
