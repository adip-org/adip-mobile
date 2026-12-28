import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_expert_bottom_nav.dart';
import '../../../../core/widgets/fw_language_button.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/sign_out_button.dart';
import '../../../expert_review/presentation/providers/referral_queue_provider.dart';
import '../../../report_management/presentation/providers/report_providers.dart';
import '../../../report_management/presentation/widgets/report_summary_tiles.dart';

/// E01 expert home. Counts come from the referral queue, with the 30-day
/// report summary and Reports link from report-management.
class ExpertHomeScreen extends ConsumerWidget {
  const ExpertHomeScreen({super.key});

  static const queueButtonKey = Key('e01-open-queue');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final queue = ref.watch(referralQueueProvider);
    final summaryAsync = ref.watch(expertHomeSummaryProvider);
    return Scaffold(
      backgroundColor: FwColors.mist,
      appBar: AppBar(
        title: Text(l10n.e01Title),
        actions: const [FwLanguageButton(), SignOutButton()],
      ),
      bottomNavigationBar: FwExpertBottomNav(
        activeTab: ExpertNavTab.home,
        onHomeTap: () {},
        onReviewTap: () => context.go(Routes.expertReferrals),
        onReportsTap: () => context.go(Routes.expertReports),
      ),
      body: queue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _loadError(context, ref),
        data: (view) {
          final page = view.page;
          if (view.failure != null || page == null) {
            return _loadError(context, ref);
          }
          return ListView(
            padding: const EdgeInsets.all(FwSpacing.page),
            children: [
              Text(
                l10n.e01Pending,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: FwSpacing.s2),
              _CountTile(value: page.pendingCount),
              const SizedBox(height: FwSpacing.s4),
              Text(
                l10n.e01Answered,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: FwSpacing.s2),
              _CountTile(value: page.answeredCount),
              const SizedBox(height: FwSpacing.s6),
              FilledButton(
                key: queueButtonKey,
                onPressed: () => context.push(Routes.expertReferrals),
                child: Text(l10n.e01OpenQueue),
              ),
              const SizedBox(height: FwSpacing.s5),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: FwColors.forest,
                  borderRadius: FwRadius.cardAll,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(FwSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.e01SummaryHeading,
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.copyWith(color: FwColors.mist),
                      ),
                      const SizedBox(height: FwSpacing.s3),
                      ReportSummaryTiles(
                        summary: summaryAsync.asData?.value,
                        onDark: true,
                      ),
                      const SizedBox(height: FwSpacing.s3),
                      FilledButton.icon(
                        onPressed: () => context.push(Routes.expertReports),
                        icon: const Icon(Icons.bar_chart_outlined),
                        label: Text(l10n.e01OpenReports),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Widget _loadError(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  return ListView(
    padding: const EdgeInsets.all(FwSpacing.page),
    children: [
      FwStateCard(
        title: l10n.e01LoadError,
        body: l10n.a01ErrorUnavailable,
        actionLabel: l10n.a00TryAgain,
        onAction: () => ref.read(referralQueueProvider.notifier).refresh(),
        icon: Icons.cloud_off_outlined,
        isDanger: true,
      ),
    ],
  );
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FwColors.fieldTint,
        borderRadius: FwRadius.cardAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(FwSpacing.s4),
        child: Text(
          '$value',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(color: FwColors.forest),
        ),
      ),
    );
  }
}
