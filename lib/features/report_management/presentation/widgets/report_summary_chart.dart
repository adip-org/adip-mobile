import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/report_models.dart';

/// Fraction of the larger of pending/answered, for bar widths (D14).
double reportBarFraction(int value, int maxValue) {
  if (maxValue <= 0 || value <= 0) return 0;
  return (value / maxValue).clamp(0.0, 1.0);
}

/// Average-reply bar fraction, scaled to a disclosed 2-day ceiling.
double averageReplyFraction(int? seconds) {
  if (seconds == null || seconds <= 0) return 0;
  return (seconds / (2 * 24 * 60 * 60)).clamp(0.0, 1.0);
}

/// Token-built summary bars for E04 (owners: Robel + Eyobed,
/// report_management). No chart package: bars are FractionallySizedBox
/// widths in theme colours, with the numbers always shown as text so the
/// chart is never the only way to read the values.
class ReportSummaryChart extends StatelessWidget {
  const ReportSummaryChart({super.key, required this.summary});

  final ReportSummary summary;

  static const Key chartKey = Key('report-summary-chart');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final maxCount = summary.pending > summary.answered
        ? summary.pending
        : summary.answered;
    return DecoratedBox(
      key: chartKey,
      decoration: BoxDecoration(
        color: FwColors.surface,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: FwColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FwSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.e04SummaryChartHeading,
              style: textTheme.titleMedium?.copyWith(color: FwColors.forest),
            ),
            const SizedBox(height: FwSpacing.s1),
            Text(
              l10n.e04SummaryChartNote,
              style: textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
            ),
            const SizedBox(height: FwSpacing.s3),
            _BarRow(
              label: l10n.e04KpiPending,
              valueLabel: '${summary.pending}',
              fraction: reportBarFraction(summary.pending, maxCount),
              color: FwColors.sprout,
            ),
            const SizedBox(height: FwSpacing.s3),
            _BarRow(
              label: l10n.e04KpiAnswered,
              valueLabel: '${summary.answered}',
              fraction: reportBarFraction(summary.answered, maxCount),
              color: FwColors.field,
            ),
            const SizedBox(height: FwSpacing.s3),
            _BarRow(
              label: l10n.e04KpiAvgReply,
              valueLabel: formatReplyDuration(summary.averageReplySeconds),
              fraction: averageReplyFraction(summary.averageReplySeconds),
              color: FwColors.forest,
            ),
            const SizedBox(height: FwSpacing.s1),
            Text(
              l10n.e04AvgReplyScale,
              style: textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.label,
    required this.valueLabel,
    required this.fraction,
    required this.color,
  });

  final String label;
  final String valueLabel;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: textTheme.bodySmall?.copyWith(color: FwColors.inkMuted),
              ),
            ),
            Text(
              valueLabel,
              style: textTheme.bodySmall?.copyWith(
                color: FwColors.forest,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: FwSpacing.s1),
        SizedBox(
          height: FwSpacing.s3,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: FwColors.line,
              borderRadius: BorderRadius.circular(FwRadius.pill),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(FwRadius.pill),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
