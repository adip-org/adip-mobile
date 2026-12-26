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
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../core/widgets/fw_status_pill.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../crop_reporting/presentation/providers/crop_providers.dart';
import '../../data/models/report_models.dart';
import '../providers/report_providers.dart';
import '../widgets/report_export_ready_sheet.dart';
import '../widgets/report_filter_sheet.dart';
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
      bottomNavigationBar: _ExpertReportsBottomNav(
        onHomeTap: () => context.go(Routes.expertHome),
        onAccountTap: () => _confirmSignOut(context, ref),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(reportDashboardProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _ForestReportsHeader(
                woredaLabel: woredaLabel,
                summary: summary,
                hasCustomFilter: hasCustomFilter,
                onFilterTap: () => _openFilterSheet(context, ref, filter),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  FwSpacing.page,
                  FwSpacing.s4,
                  FwSpacing.page,
                  FwSpacing.s6,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ActiveFilterStrip(
                      filter: filter,
                      onTap: () => _openFilterSheet(context, ref, filter),
                    ),
                    const SizedBox(height: FwSpacing.s3),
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
                        message: l10n.e04FileSavedBanner(exportState.savedPath!),
                        tone: FwBannerTone.info,
                      ),
                      const SizedBox(height: FwSpacing.s3),
                    ],
                    FilledButton.icon(
                      onPressed:
                          hasExportableCases && !exportState.isExporting
                              ? () => _handleExport(
                                  context,
                                  ref,
                                  filter,
                                  exportCount,
                                )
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
                    const SizedBox(height: FwSpacing.s4),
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
                          onAction: () =>
                              ref.read(reportDashboardProvider.notifier).refresh(),
                        );
                      },
                      data: (data) {
                        if (!data.summary.hasCases && data.rows.isEmpty) {
                          return FwStateCard(
                            icon: Icons.inbox_outlined,
                            title: l10n.e04EmptyTitle,
                            body: l10n.e04EmptyBody,
                            actionLabel: l10n.e04ResetFilters,
                            onAction: () {
                              ref.read(reportFilterProvider.notifier).reset();
                              ref
                                  .read(reportExportProvider.notifier)
                                  .clearMessages();
                            },
                          );
                        }

                        final matchTotal =
                            data.nextCursor == null
                                ? data.rows.length
                                : data.summary.pending + data.summary.answered;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (data.cropBreakdown.isNotEmpty) ...[
                              _CropBreakdownCard(
                                breakdown: data.cropBreakdown,
                              ),
                              const SizedBox(height: FwSpacing.s4),
                            ],
                            Text(
                              l10n.e04MatchingCases(matchTotal),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: FwColors.forest),
                            ),
                            const SizedBox(height: FwSpacing.s2),
                            for (final row in data.rows) ...[
                              _ReportCaseTile(
                                row: row,
                                dateFormat: _rowDateFormat,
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
                                          .read(reportDashboardProvider.notifier)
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
      builder: (_) => ReportExportReadySheet(
        file: file,
        totalCount: totalCount,
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutDialogTitle),
        content: Text(l10n.signOutDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.signOutStaySignedIn),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(reportFileSharerProvider).clearCachedReports();
      await ref.read(sessionProvider.notifier).signOut();
    }
  }
}

class _ForestReportsHeader extends StatelessWidget {
  const _ForestReportsHeader({
    required this.woredaLabel,
    required this.summary,
    required this.hasCustomFilter,
    required this.onFilterTap,
  });

  final String woredaLabel;
  final ReportSummary? summary;
  final bool hasCustomFilter;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: FwColors.forest,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: SafeArea(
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
                            color: FwColors.mistSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: FwSpacing.s2),
                  InkWell(
                    onTap: onFilterTap,
                    borderRadius: BorderRadius.circular(FwRadius.pill),
                    child: Ink(
                      decoration: BoxDecoration(
                        color: FwColors.forestRaised,
                        borderRadius: BorderRadius.circular(FwRadius.pill),
                        border: Border.all(color: FwColors.forestLine),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: FwSpacing.s3,
                        vertical: FwSpacing.s2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.tune,
                            size: 18,
                            color: FwColors.mist,
                          ),
                          const SizedBox(width: FwSpacing.s1),
                          Text(
                            l10n.e04FilterButton,
                            style: textTheme.labelMedium?.copyWith(
                              color: FwColors.mist,
                            ),
                          ),
                          if (hasCustomFilter) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: FwColors.sprout,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FwSpacing.s4),
              ReportSummaryTiles(summary: summary, onDark: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveFilterStrip extends StatelessWidget {
  const _ActiveFilterStrip({required this.filter, required this.onTap});

  final ReportFilter filter;
  final VoidCallback onTap;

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

    return InkWell(
      onTap: onTap,
      borderRadius: FwRadius.cardAll,
      child: Ink(
        decoration: BoxDecoration(
          color: FwColors.surface,
          borderRadius: FwRadius.cardAll,
          border: Border.all(color: FwColors.line),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: FwSpacing.s3,
          vertical: FwSpacing.s2,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.date_range_outlined,
              size: 18,
              color: FwColors.inkMuted,
            ),
            const SizedBox(width: FwSpacing.s2),
            Expanded(
              child: Text(
                '$fromStr – $toStr · $statusStr',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(color: FwColors.forest),
              ),
            ),
            Text(
              l10n.e04FilterButton,
              style: textTheme.labelMedium?.copyWith(color: FwColors.field),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropBreakdownCard extends StatelessWidget {
  const _CropBreakdownCard({required this.breakdown});

  final List<CropCaseBreakdown> breakdown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final maxCount = breakdown.first.count;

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
            Text(
              l10n.e04CropsHeading,
              style: textTheme.titleMedium?.copyWith(color: FwColors.forest),
            ),
            const SizedBox(height: FwSpacing.s3),
            for (var i = 0; i < breakdown.length; i++) ...[
              _CropBarRow(
                item: breakdown[i],
                maxCount: maxCount,
                isPrimary: i == 0,
              ),
              if (i < breakdown.length - 1) const SizedBox(height: FwSpacing.s3),
            ],
          ],
        ),
      ),
    );
  }
}

class _CropBarRow extends StatelessWidget {
  const _CropBarRow({
    required this.item,
    required this.maxCount,
    required this.isPrimary,
  });

  final CropCaseBreakdown item;
  final int maxCount;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final ratio = maxCount <= 0 ? 0.0 : (item.count / maxCount).clamp(0.0, 1.0);
    final countLabel = item.count == 1
        ? l10n.e04OneCase
        : l10n.e04ManyCases(item.count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.cropName,
                style: textTheme.bodyMedium?.copyWith(color: FwColors.forest),
              ),
            ),
            Text(
              countLabel,
              style: textTheme.labelMedium?.copyWith(color: FwColors.inkMuted),
            ),
          ],
        ),
        const SizedBox(height: FwSpacing.s1),
        ClipRRect(
          borderRadius: BorderRadius.circular(FwRadius.pill),
          child: SizedBox(
            height: 8,
            child: DecoratedBox(
              decoration: const BoxDecoration(color: FwColors.mist),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: ratio,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isPrimary ? FwColors.field : FwColors.forest,
                      borderRadius: BorderRadius.circular(FwRadius.pill),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportCaseTile extends StatelessWidget {
  const _ReportCaseTile({required this.row, required this.dateFormat});

  final ReportRow row;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final (statusLabel, tone) = switch (row.status) {
      'referred' => (l10n.e04StatusReferred, FwStatusTone.attention),
      'answered' => (l10n.e04StatusAnswered, FwStatusTone.done),
      'assessed' => (l10n.e04StatusAssessed, FwStatusTone.pending),
      _ => (l10n.e04StatusSubmitted, FwStatusTone.neutral),
    };
    final localCreated = row.createdAt.toUtc().add(
      ReportFilter.addisAbabaOffset,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: FwColors.surface,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: FwColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FwSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${row.cropName}  ${row.shortRef}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      color: FwColors.forest,
                    ),
                  ),
                ),
                const SizedBox(width: FwSpacing.s2),
                FwStatusPill(label: statusLabel, tone: tone),
              ],
            ),
            const SizedBox(height: FwSpacing.s2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    dateFormat.format(localCreated),
                    style: textTheme.bodySmall?.copyWith(
                      color: FwColors.inkMuted,
                    ),
                  ),
                ),
                if (row.replySeconds != null)
                  Text(
                    l10n.e04ReplyDuration(
                      formatReplyDuration(row.replySeconds),
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      color: FwColors.forest,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpertReportsBottomNav extends StatelessWidget {
  const _ExpertReportsBottomNav({
    required this.onHomeTap,
    required this.onAccountTap,
  });

  final VoidCallback onHomeTap;
  final VoidCallback onAccountTap;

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
                icon: Icons.home_outlined,
                label: l10n.navHome,
                selected: false,
                onTap: onHomeTap,
              ),
              _ExpertNavItem(
                icon: Icons.bar_chart,
                label: l10n.navReports,
                selected: true,
                onTap: () {},
              ),
              _ExpertNavItem(
                icon: Icons.person_outline,
                label: l10n.navAccount,
                selected: false,
                onTap: onAccountTap,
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
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
