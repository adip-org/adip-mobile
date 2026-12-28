import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_expert_bottom_nav.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/referral.dart';
import '../providers/referral_queue_provider.dart';

/// E02 referral queue: loading, empty, error, and pull to refresh.
class ReferralQueueScreen extends ConsumerWidget {
  const ReferralQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final queue = ref.watch(referralQueueProvider);
    return Scaffold(
      backgroundColor: FwColors.mist,
      appBar: AppBar(title: Text(l10n.e02Title)),
      bottomNavigationBar: FwExpertBottomNav(
        activeTab: ExpertNavTab.review,
        onHomeTap: () => context.go(Routes.expertHome),
        onReviewTap: () {},
        onReportsTap: () => context.go(Routes.expertReports),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(referralQueueProvider.notifier).refresh(),
        child: queue.when(
          loading: () => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: FwSpacing.s8),
              Center(child: CircularProgressIndicator()),
            ],
          ),
          error: (_, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(FwSpacing.page),
            children: [
              FwStateCard(
                title: l10n.e01LoadError,
                body: l10n.a01ErrorUnavailable,
                actionLabel: l10n.a00TryAgain,
                onAction: () =>
                    ref.read(referralQueueProvider.notifier).refresh(),
                icon: Icons.cloud_off_outlined,
                isDanger: true,
              ),
            ],
          ),
          data: (view) {
            final page = view.page;
            if (view.failure != null || page == null) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(FwSpacing.page),
                children: [
                  FwStateCard(
                    title: l10n.e01LoadError,
                    body: l10n.a01ErrorUnavailable,
                    actionLabel: l10n.a00TryAgain,
                    onAction: () =>
                        ref.read(referralQueueProvider.notifier).refresh(),
                    icon: Icons.cloud_off_outlined,
                    isDanger: true,
                  ),
                ],
              );
            }
            if (page.items.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(FwSpacing.page),
                children: [
                  FwStateCard(
                    title: l10n.e02EmptyTitle,
                    body: l10n.e02EmptyBody,
                  ),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(FwSpacing.page),
              itemCount: page.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: FwSpacing.s3),
              itemBuilder: (context, index) =>
                  _ReferralRow(item: page.items[index]),
            );
          },
        ),
      ),
    );
  }
}

class _ReferralRow extends StatelessWidget {
  const _ReferralRow({required this.item});

  final ReferralSummary item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = item.isAnswered ? l10n.e01Answered : l10n.e01Pending;
    return Material(
      color: FwColors.surface,
      child: ListTile(
        title: Text(item.cropName),
        subtitle: Text(status),
        minVerticalPadding: FwSpacing.s3,
        onTap: () => context.push(Routes.expertReferralPath(item.id)),
      ),
    );
  }
}
