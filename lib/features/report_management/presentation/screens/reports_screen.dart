import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_centered_empty_state.dart';
import '../../../../core/widgets/fw_expert_bottom_nav.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../crop_reporting/presentation/providers/crop_providers.dart';
import '../../../crop_reporting/presentation/widgets/case_photo_image.dart';
import '../../../expert_review/data/models/referral.dart';
import '../../../expert_review/presentation/providers/referral_queue_provider.dart';
import '../../data/models/report_models.dart';
import '../providers/report_providers.dart';
import '../widgets/report_export_ready_sheet.dart';
import '../widgets/report_filter_sheet.dart';
import '../widgets/report_summary_chart.dart';
import '../widgets/report_summary_tiles.dart';

/// E04 Reports screen (owner: Robel): worker woreda KPI summary, crop breakdown,
/// filtered matching case rows, and Excel (.xlsx) export.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  static final _rangeDateFormat = DateFormat('MMM d');
  static final _rowDateFormat = DateFormat('MMM d, yyyy');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(reportFilterProvider);
    final defaultFilter = ReportFilter.defaultLast30Days(
      ref.watch(clockProvider)(),
    );
    final hasCustomFilter = !filter.sameAs(defaultFilter);
    final dashboardAsync = ref.watch(reportDashboardProvider);
    final exportState = ref.watch(reportExportProvider);
    final useMocks = ref.watch(appConfigProvider).useMocks;
    final assignedNames = useMocks
        ? const <String>[]
        : ref
              .watch(assignedLocationsProvider)
              .maybeWhen(
                data: (locations) => [for (final l in locations) l.woredaName],
                orElse: () => const <String>[],
              );

    final woredaLabel = assignedNames.isEmpty
        ? l10n.e04AssignedWoreda
        : assignedNames.join(', ');

    final data = dashboardAsync.asData?.value;
    final summary = data?.summary;
    final referralByCaseId = <String, ReferralSummary>{};
    final queueItems = ref
        .watch(referralQueueProvider)
        .asData
        ?.value
        .page
        ?.items;
    if (queueItems != null) {
      for (final refItem in queueItems) {
        referralByCaseId[refItem.caseId] = refItem;
      }
    }
    final hasExportableCases =
        filter.isValid &&
        data != null &&
        (data.summary.hasCases || data.rows.isNotEmpty);
    final exportCount = data == null
        ? 0
        : (data.summary.hasCases
              ? data.summary.pending + data.summary.answered
              : data.rows.length);

    return Scaffold(
      backgroundColor: FwColors.mist,
      bottomNavigationBar: FwExpertBottomNav(
        activeTab: ExpertNavTab.reports,
        onHomeTap: () => context.go(Routes.expertHome),
        onReviewTap: () => context.go(Routes.expertReferrals),
        onReportsTap: () {},
        onAccountTap: () => context.go(Routes.expertAccount),
      ),
      body: RefreshIndicator(
        onRefresh: () => Future.wait([
          ref.read(reportDashboardProvider.notifier).refresh(),
          ref.read(referralQueueProvider.notifier).refresh(),
        ]),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _ForestReportsHeader(
                woredaLabel: woredaLabel,
                filter: filter,
                summary: summary,
                hasCustomFilter: hasCustomFilter,
                onFilterTap: () => _openFilterSheet(context, ref, filter),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  FwSpacing.page,
                  FwSpacing.s2,
                  FwSpacing.page,
                  FwSpacing.s6,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!filter.isValid) ...[
                      FwMessageBanner(
                        message: l10n.e04InvalidDateRange,
                        tone: FwBannerTone.danger,
                      ),
                      const SizedBox(height: FwSpacing.s3),
                    ],
                    if (exportState.failure != null) ...[
                      FwMessageBanner(
                        message: l10n.e04ExportFailed,
                        tone: FwBannerTone.danger,
                      ),
                      const SizedBox(height: FwSpacing.s3),
                    ],
                    if (exportState.savedPath != null) ...[
                      FwMessageBanner(
                        message: l10n.e04FileSavedBanner(
                          exportState.savedPath!,
                        ),
                        tone: FwBannerTone.info,
                      ),
                      const SizedBox(height: FwSpacing.s3),
                    ],
                    dashboardAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: FwSpacing.s8),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (err, _) {
                        final isForbidden =
                            err is AppFailure &&
                            err.kind == FailureKind.forbidden;
                        return FwStateCard(
                          isDanger: true,
                          icon: isForbidden
                              ? Icons.lock_outline
                              : Icons.cloud_off_outlined,
                          title: l10n.e04LoadErrorTitle,
                          body: isForbidden
                              ? l10n.e04AccessDeniedBody
                              : l10n.e04LoadErrorBody,
                          actionLabel: l10n.f01Retry,
                          onAction: () => ref
                              .read(reportDashboardProvider.notifier)
                              .refresh(),
                        );
                      },
                      data: (data) {
                        if (!data.summary.hasCases && data.rows.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: FwSpacing.s6,
                            ),
                            child: FwCenteredEmptyState(
                              icon: const Icon(Icons.filter_alt_outlined),
                              title: l10n.e04EmptyTitle,
                              body: l10n.e04EmptyBody,
                              actionLabel: l10n.e04ResetFilters,
                              secondaryAction: true,
                              onAction: () {
                                ref.read(reportFilterProvider.notifier).reset();
                                ref
                                    .read(reportExportProvider.notifier)
                                    .clearMessages();
                              },
                            ),
                          );
                        }

                        final matchTotal = data.nextCursor == null
                            ? data.rows.length
                            : data.summary.pending + data.summary.answered;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (data.summary.hasCases) ...[
                              ReportSummaryChart(summary: data.summary),
                              const SizedBox(height: FwSpacing.s4),
                            ],
                            if (data.cropBreakdown.isNotEmpty) ...[
                              _CropBreakdownCard(
                                breakdown: data.cropBreakdown,
                                rows: data.rows,
                              ),
                              const SizedBox(height: FwSpacing.s4),
                            ],
                            Text(
                              l10n.e04MatchingCases(matchTotal),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: FwColors.inkSoft),
                            ),
                            const SizedBox(height: FwSpacing.s2),
                            for (final row in data.rows) ...[
                              _ReportCaseTile(
                                row: row,
                                dateFormat: _rowDateFormat,
                                photoId: referralByCaseId[row.caseId]?.photoId,
                                onTap: referralByCaseId[row.caseId] == null
                                    ? null
                                    : () => context.push(
                                        Routes.expertReferralPath(
                                          referralByCaseId[row.caseId]!.id,
                                        ),
                                      ),
                              ),
                              const SizedBox(height: FwSpacing.s2),
                            ],
                            if (data.loadMoreFailure != null) ...[
                              const SizedBox(height: FwSpacing.s2),
                              FwMessageBanner(
                                message: l10n.e04LoadErrorBody,
                                tone: FwBannerTone.danger,
                              ),
                            ],
                            if (data.nextCursor != null) ...[
                              const SizedBox(height: FwSpacing.s2),
                              OutlinedButton(
                                onPressed: data.isLoadingMore
                                    ? null
                                    : () => ref
                                          .read(
                                            reportDashboardProvider.notifier,
                                          )
                                          .loadMore(),
                                child: data.isLoadingMore
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(l10n.e04LoadMore),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: FwSpacing.s4),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        disabledBackgroundColor: FwColors.fieldTint,
                        disabledForegroundColor: FwColors.inkSoft,
                      ),
                      onPressed: hasExportableCases && !exportState.isExporting
                          ? () =>
                                _handleExport(context, ref, filter, exportCount)
                          : null,
                      icon: exportState.isExporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: FwColors.surface,
                              ),
                            )
                          : const Icon(Icons.download_outlined),
                      label: Text(
                        exportState.isExporting
                            ? l10n.e04Exporting
                            : l10n.e04ExportExcel,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openFilterSheet(
    BuildContext context,
    WidgetRef ref,
    ReportFilter current,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FwColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: FwRadius.sheetTop),
      builder: (_) => ReportFilterSheet(
        initialFilter: current,
        onApply: (next) {
          ref.read(reportExportProvider.notifier).clearMessages();
          ref.read(reportFilterProvider.notifier).apply(next);
        },
        onReset: () {
          ref.read(reportExportProvider.notifier).clearMessages();
          ref.read(reportFilterProvider.notifier).reset();
        },
      ),
    );
  }

  Future<void> _handleExport(
    BuildContext context,
    WidgetRef ref,
    ReportFilter filter,
    int totalCount,
  ) async {
    final file = await ref
        .read(reportExportProvider.notifier)
        .downloadExport(filter);
    if (file == null || !context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FwColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: FwRadius.sheetTop),
      builder: (_) =>
          ReportExportReadySheet(file: file, totalCount: totalCount),
    );
  }
}

class _ForestReportsHeader extends StatelessWidget {
  const _ForestReportsHeader({
    required this.woredaLabel,
    required this.filter,
    required this.summary,
    required this.hasCustomFilter,
    required this.onFilterTap,
  });

  final String woredaLabel;
  final ReportFilter filter;
  final ReportSummary? summary;
  final bool hasCustomFilter;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final fromStr = ReportsScreen._rangeDateFormat.format(filter.fromDay);
    final toStr = ReportsScreen._rangeDateFormat.format(filter.toDay);
    final statusStr = switch (filter.status) {
      ReportStatusFilter.all => l10n.e04StatusAll,
      ReportStatusFilter.referred => l10n.e04StatusReferred,
      ReportStatusFilter.answered => l10n.e04StatusAnswered,
    };

    return DecoratedBox(
      decoration: const BoxDecoration(color: FwColors.forest),
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                FwSpacing.page,
                FwSpacing.s3,
                FwSpacing.page,
                FwSpacing.s5,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.e04Title,
                              style: textTheme.headlineSmall?.copyWith(
                                color: FwColors.mist,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              woredaLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: FwColors.mistMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: FwSpacing.s2),
                      IconButton(
                        tooltip: l10n.e04FilterButton,
                        onPressed: onFilterTap,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(
                            FwSpacing.touchTarget,
                            FwSpacing.touchTarget,
                          ),
                          shape: const CircleBorder(
                            side: BorderSide(color: FwColors.forestLine),
                          ),
                          foregroundColor: FwColors.mist,
                        ),
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(Icons.filter_alt_outlined),
                            if (hasCustomFilter)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: FwColors.sprout,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FwSpacing.s3),
                  Wrap(
                    spacing: FwSpacing.s2,
                    runSpacing: FwSpacing.s2,
                    children: [
                      _HeaderFilterChip(
                        icon: Icons.calendar_today_outlined,
                        iconColor: FwColors.sprout,
                        label: '$fromStr – $toStr',
                        onTap: onFilterTap,
                      ),
                      _HeaderFilterChip(
                        label: l10n.e04StatusPill(statusStr),
                        onTap: onFilterTap,
                      ),
                    ],
                  ),
                  const SizedBox(height: FwSpacing.s3),
                  ReportSummaryTiles(
                    summary: summary,
                    onDark: true,
                    pendingSubtitle: l10n.e04WaitingShort,
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 20,
            decoration: const BoxDecoration(
              color: FwColors.mist,
              borderRadius: FwRadius.sheetTop,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderFilterChip extends StatelessWidget {
  const _HeaderFilterChip({
    this.icon,
    this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData? icon;
  final Color? iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: FwRadius.controlAll,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: FwRadius.controlAll,
          border: Border.all(color: FwColors.forestLine),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: FwSpacing.s3,
          vertical: FwSpacing.s2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: iconColor ?? FwColors.mist),
              const SizedBox(width: FwSpacing.s2),
            ],
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: FwColors.mist),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropBreakdownCard extends StatelessWidget {
  const _CropBreakdownCard({required this.breakdown, required this.rows});

  final List<CropCaseBreakdown> breakdown;
  final List<ReportRow> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final maxCount = breakdown.first.count;

    final splitByCrop = <String, ({int answered, int early})>{};
    for (final row in rows) {
      final current = splitByCrop[row.cropName] ?? (answered: 0, early: 0);
      if (row.status == 'answered') {
        splitByCrop[row.cropName] = (
          answered: current.answered + 1,
          early: current.early,
        );
      } else {
        splitByCrop[row.cropName] = (
          answered: current.answered,
          early: current.early + 1,
        );
      }
    }

    return DecoratedBox(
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.e04CropsHeading,
                    style: textTheme.titleMedium?.copyWith(
                      color: FwColors.forest,
                    ),
                  ),
                ),
                const SizedBox(width: FwSpacing.s2),
                _LegendDot(
                  color: FwColors.field,
                  label: l10n.e04StatusAnswered,
                ),
                const SizedBox(width: FwSpacing.s3),
                _LegendDot(color: FwColors.line, label: l10n.e04StatusAssessed),
              ],
            ),
            const SizedBox(height: FwSpacing.s3),
            for (var i = 0; i < breakdown.length; i++) ...[
              _CropBarRow(
                item: breakdown[i],
                maxCount: maxCount,
                split: splitByCrop[breakdown[i].cropName],
              ),
              if (i < breakdown.length - 1)
                const SizedBox(height: FwSpacing.s3),
            ],
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: FwSpacing.s1),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: FwColors.inkSoft),
        ),
      ],
    );
  }
}

class _CropBarRow extends StatelessWidget {
  const _CropBarRow({required this.item, required this.maxCount, this.split});

  final CropCaseBreakdown item;
  final int maxCount;
  final ({int answered, int early})? split;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ratio = maxCount <= 0
        ? 0.0
        : ((item.count / maxCount) * 0.78).clamp(0.0, 0.78);
    final splitTotal = (split?.answered ?? 0) + (split?.early ?? 0);
    final answeredFlex = splitTotal > 0 ? split!.answered : item.count;
    final earlyFlex = splitTotal > 0 ? split!.early : 0;

    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            item.cropName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: FwColors.inkMuted),
          ),
        ),
        const SizedBox(width: FwSpacing.s2),
        Expanded(
          child: SizedBox(
            height: 12,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: ratio,
                heightFactor: 1,
                child: Row(
                  children: [
                    if (answeredFlex > 0)
                      Expanded(
                        flex: answeredFlex,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: FwColors.field,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    if (answeredFlex > 0 && earlyFlex > 0)
                      const SizedBox(width: 4),
                    if (earlyFlex > 0)
                      Expanded(
                        flex: earlyFlex,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: FwColors.line,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: FwSpacing.s2),
        SizedBox(
          width: 28,
          child: Text(
            '${item.count}',
            textAlign: TextAlign.right,
            style: textTheme.bodySmall?.copyWith(color: FwColors.forest),
          ),
        ),
      ],
    );
  }
}

class _ReportCaseTile extends StatelessWidget {
  const _ReportCaseTile({
    required this.row,
    required this.dateFormat,
    this.photoId,
    this.onTap,
  });

  final ReportRow row;
  final DateFormat dateFormat;
  final String? photoId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final statusLabel = switch (row.status) {
      'referred' => l10n.e04StatusReferred,
      'answered' => l10n.e04StatusAnswered,
      'assessed' => l10n.e04StatusAssessed,
      _ => l10n.e04StatusSubmitted,
    };
    final localCreated = row.createdAt.toUtc().add(
      ReportFilter.addisAbabaOffset,
    );
    final metaText = row.replySeconds != null
        ? l10n.e04ReplyDuration(formatReplyDuration(row.replySeconds))
        : dateFormat.format(localCreated);

    return Material(
      color: FwColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: FwRadius.controlAll,
        side: BorderSide(color: FwColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FwSpacing.s3,
            vertical: FwSpacing.s3,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: CasePhotoImage.byId(
                    caseId: row.caseId,
                    photoId: photoId,
                    fit: BoxFit.cover,
                    cacheWidth: 200,
                    placeholderIconSize: 20,
                    showIconWhileLoading: true,
                  ),
                ),
              ),
              const SizedBox(width: FwSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${row.cropName}, ${row.shortRef}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: FwColors.forest,
                      ),
                    ),
                    Text(
                      metaText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: FwColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: FwSpacing.s2),
              _ReportStatusChip(status: row.status, label: statusLabel),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportStatusChip extends StatelessWidget {
  const _ReportStatusChip({required this.status, required this.label});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (status) {
      'answered' => (FwColors.surface, FwColors.line, FwColors.inkMuted),
      'assessed' => (
        FwColors.fieldTint,
        FwColors.fieldTint,
        FwColors.fieldDeep,
      ),
      'referred' => (FwColors.sprout, FwColors.field, FwColors.forest),
      _ => (FwColors.mist, FwColors.line, FwColors.inkMuted),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(FwRadius.pill),
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: fg,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
