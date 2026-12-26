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
  });

  final ReportSummary? summary;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pendingValue = summary == null ? '—' : '${summary!.pending}';
    final answeredValue = summary == null ? '—' : '${summary!.answered}';
    final avgValue = formatReplyDuration(summary?.averageReplySeconds);

    return Row(
      children: [
        Expanded(
          child: _KpiTile(
            label: l10n.e04KpiPending,
            value: pendingValue,
            onDark: onDark,
          ),
        ),
        const SizedBox(width: FwSpacing.s2),
        Expanded(
          child: _KpiTile(
            label: l10n.e04KpiAnswered,
            value: answeredValue,
            onDark: onDark,
          ),
        ),
        const SizedBox(width: FwSpacing.s2),
        Expanded(
          child: _KpiTile(
            label: l10n.e04KpiAvgReply,
            value: avgValue,
            onDark: onDark,
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.onDark,
  });

  final String label;
  final String value;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bg = onDark ? FwColors.forestRaised : FwColors.surface;
    final borderColor = onDark ? FwColors.forestLine : FwColors.line;
    final valueColor = onDark ? FwColors.mist : FwColors.forest;
    final labelColor = onDark ? FwColors.mistSoft : FwColors.inkMuted;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FwSpacing.s3,
          vertical: FwSpacing.s3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(color: valueColor),
            ),
            const SizedBox(height: FwSpacing.s1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(color: labelColor),
            ),
          ],
        ),
      ),
    );
  }
}
