import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_expert_bottom_nav.dart';
import '../../../../core/widgets/fw_language_button.dart';
import '../../../../core/widgets/fw_logo_mark.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../expert_review/presentation/providers/referral_queue_provider.dart';
import '../../../expert_review/presentation/widgets/referral_card.dart';
import '../../../report_management/data/models/report_models.dart';
import '../../../report_management/presentation/providers/report_providers.dart';
import '../../../report_management/presentation/widgets/report_filter_sheet.dart';
import '../../../report_management/presentation/widgets/report_summary_tiles.dart';
import '../widgets/expert_sign_out.dart';

/// E01 Expert dashboard matching E01.dc.html and E01-after.dc.html.
class ExpertHomeScreen extends ConsumerWidget {
  const ExpertHomeScreen({super.key});

  static const queueButtonKey = Key('e01-open-queue');
  static const periodFilterKey = Key('e01-period-filter');
  static final _periodFormat = DateFormat('d MMM');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final queue = ref.watch(referralQueueProvider);
    final summaryAsync = ref.watch(expertHomeSummaryProvider);
    final filter = ref.watch(reportFilterProvider);
    final woredaName = expertWoredaLabel(ref, l10n);

    return Scaffold(
      backgroundColor: FwColors.mist,
      bottomNavigationBar: FwExpertBottomNav(
        activeTab: ExpertNavTab.home,
        onHomeTap: () {},
        onReviewTap: () => context.go(Routes.expertReferrals),
        onReportsTap: () => context.go(Routes.expertReports),
        onAccountTap: () => confirmExpertSignOut(context, ref),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(referralQueueProvider.notifier).refresh();
          ref.invalidate(expertHomeSummaryProvider);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _ForestExpertHeader(
                woredaName: woredaName,
                filter: filter,
                summary: summaryAsync.asData?.value,
                onPeriodTap: () => _openFilterSheet(context, ref, filter),
                onAccountTap: () => confirmExpertSignOut(context, ref),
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
                    FilledButton.icon(
                      key: queueButtonKey,
                      onPressed: () => context.push(Routes.expertReferrals),
                      icon: const Icon(Icons.assignment_turned_in_outlined),
                      label: Text(l10n.e01ReviewCases),
                    ),
                    const SizedBox(height: FwSpacing.s4),
                    queue.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: FwSpacing.s6),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, _) => FwStateCard(
                        title: l10n.e01LoadError,
                        body: l10n.a01ErrorUnavailable,
                        actionLabel: l10n.a00TryAgain,
                        onAction: () =>
                            ref.read(referralQueueProvider.notifier).refresh(),
                        icon: Icons.cloud_off_outlined,
                        isDanger: true,
                      ),
                      data: (view) {
                        final page = view.page;
                        if (view.failure != null || page == null) {
                          return FwStateCard(
                            title: l10n.e01LoadError,
                            body: l10n.a01ErrorUnavailable,
                            actionLabel: l10n.a00TryAgain,
                            onAction: () => ref
                                .read(referralQueueProvider.notifier)
                                .refresh(),
                            icon: Icons.cloud_off_outlined,
                            isDanger: true,
                          );
                        }

                        final pending = page.items
                            .where((item) => !item.isAnswered)
                            .toList();

                        if (pending.isEmpty) {
                          return _EmptyPendingCard(
                            message: l10n.e01NoPendingCases,
                          );
                        }

                        final latest = pending.first;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.e01LatestPending,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.go(Routes.expertReferrals),
                                  child: Text(l10n.f01ViewAll),
                                ),
                              ],
                            ),
                            const SizedBox(height: FwSpacing.s2),
                            ReferralCard(
                              item: latest,
                              onTap: () => context.push(
                                Routes.expertReferralPath(latest.id),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: FwSpacing.s3),
                    Center(
                      child: TextButton(
                        onPressed: () => context.go(Routes.expertReports),
                        child: Text(l10n.e01OpenReportsLink),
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
}

class _ForestExpertHeader extends StatelessWidget {
  const _ForestExpertHeader({
    required this.woredaName,
    required this.filter,
    required this.summary,
    required this.onPeriodTap,
    required this.onAccountTap,
  });

  final String woredaName;
  final ReportFilter filter;
  final ReportSummary? summary;
  final VoidCallback onPeriodTap;
  final VoidCallback onAccountTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final fromLabel = ExpertHomeScreen._periodFormat.format(filter.fromDay);
    final toLabel = ExpertHomeScreen._periodFormat.format(filter.toDay);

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
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: FwColors.forestRaised,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const FwLogoMark(size: 22),
                      ),
                      const SizedBox(width: FwSpacing.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.e01Title,
                              style: textTheme.titleMedium?.copyWith(
                                color: FwColors.mist,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              l10n.e01AssignedArea(woredaName),
                              style: textTheme.bodySmall?.copyWith(
                                color: FwColors.mistMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const FwLanguageButton(onDark: true),
                      const SizedBox(width: FwSpacing.s1),
                      IconButton(
                        tooltip: l10n.navAccount,
                        onPressed: onAccountTap,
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
                        icon: const Icon(Icons.person_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: FwSpacing.s3),
                  InkWell(
                    key: ExpertHomeScreen.periodFilterKey,
                    onTap: onPeriodTap,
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
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: FwColors.sprout,
                          ),
                          const SizedBox(width: FwSpacing.s2),
                          Text(
                            '$fromLabel – $toLabel',
                            style: textTheme.labelMedium?.copyWith(
                              color: FwColors.mist,
                            ),
                          ),
                          const SizedBox(width: FwSpacing.s1),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: FwColors.mistMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: FwSpacing.s3),
                  ReportSummaryTiles(
                    summary: summary,
                    onDark: true,
                    pendingSubtitle: l10n.e01WaitingForYou,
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

class _EmptyPendingCard extends StatelessWidget {
  const _EmptyPendingCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FwColors.surface,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: FwColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FwSpacing.s6),
        child: Column(
          children: [
            const Icon(Icons.check, color: FwColors.field, size: 32),
            const SizedBox(height: FwSpacing.s2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: FwColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
