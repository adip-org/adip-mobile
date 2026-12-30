import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_expert_bottom_nav.dart';
import '../../../../core/widgets/fw_search_field.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../core/widgets/fw_load_more.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/referral_queue_provider.dart';
import '../widgets/referral_card.dart';

enum _QueueFilterTab { pending, answered }

/// E02 referral queue matching E02.dc.html and E02-empty.dc.html.
class ReferralQueueScreen extends ConsumerStatefulWidget {
  const ReferralQueueScreen({super.key});

  @override
  ConsumerState<ReferralQueueScreen> createState() =>
      _ReferralQueueScreenState();
}

class _ReferralQueueScreenState extends ConsumerState<ReferralQueueScreen> {
  _QueueFilterTab _tab = _QueueFilterTab.pending;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final queue = ref.watch(referralQueueProvider);
    final woredaName = expertWoredaLabel(ref, l10n);

    return Scaffold(
      backgroundColor: FwColors.mist,
      bottomNavigationBar: FwExpertBottomNav(
        activeTab: ExpertNavTab.review,
        onHomeTap: () => context.go(Routes.expertHome),
        onReviewTap: () {},
        onReportsTap: () => context.go(Routes.expertReports),
        onAccountTap: () => context.go(Routes.expertAccount),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FwSpacing.page,
                FwSpacing.s3,
                FwSpacing.page,
                FwSpacing.s2,
              ),
              child: Column(
                children: [
                  Text(
                    l10n.e02Heading,
                    style: textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    woredaName,
                    style: textTheme.bodySmall?.copyWith(
                      color: FwColors.inkSoft,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: FwSpacing.s3),
                  _QueueSegmentedTabs(
                    active: _tab,
                    pendingLabel: l10n.e01Pending,
                    answeredLabel: l10n.e01Answered,
                    onChanged: (next) => setState(() => _tab = next),
                  ),
                  const SizedBox(height: FwSpacing.s3),
                  // Client-side search by crop name over the loaded
                  // referrals only, combined with the tab above. It stays
                  // in the header so the query can be cleared even when
                  // nothing matches. When load more lands (PR #12), keep
                  // its button visible below a no-matches card while more
                  // pages exist.
                  FwSearchField(
                    controller: _searchController,
                    hint: l10n.listSearchHint,
                    clearLabel: l10n.listSearchClear,
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(referralQueueProvider.notifier).refresh(),
                child: queue.when(
                  loading: () => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: FwSpacing.s8),
                      Center(child: CircularProgressIndicator()),
                    ],
                  ),
                  error: (_, _) => _errorList(context, ref, l10n),
                  data: (view) {
                    final page = view.page;
                    if (view.failure != null || page == null) {
                      return _errorList(context, ref, l10n);
                    }
                    final items = page.items.where((item) {
                      final inTab = _tab == _QueueFilterTab.pending
                          ? !item.isAnswered
                          : item.isAnswered;
                      return inTab &&
                          matchesCropNameSearch(item.cropName, _searchQuery);
                    }).toList();

                    final hasMore = page.nextCursor?.isNotEmpty ?? false;
                    if (items.isEmpty &&
                        !hasMore &&
                        _searchQuery.trim().isNotEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(FwSpacing.page),
                        children: [
                          FwStateCard(
                            title: l10n.listSearchNoMatches,
                            body: l10n.listSearchNoMatchesBody,
                            icon: Icons.search_off_outlined,
                          ),
                        ],
                      );
                    }

                    if (items.isEmpty && !hasMore) {
                      return _EmptyQueueView(
                        isPendingTab: _tab == _QueueFilterTab.pending,
                        onRefresh: () =>
                            ref.read(referralQueueProvider.notifier).refresh(),
                      );
                    }

                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        FwSpacing.page,
                        FwSpacing.s2,
                        FwSpacing.page,
                        FwSpacing.s6,
                      ),
                      itemCount: items.length + (hasMore ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: FwSpacing.s3),
                      itemBuilder: (context, index) => index == items.length
                          ? FwLoadMore(
                              onLoadMore: ref
                                  .read(referralQueueProvider.notifier)
                                  .loadMore,
                              label: l10n.listLoadMore,
                              errorLabel: l10n.listLoadMoreError,
                            )
                          : ReferralCard(
                              item: items[index],
                              onTap: () => context.push(
                                Routes.expertReferralPath(items[index].id),
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorList(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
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
}

class _QueueSegmentedTabs extends StatelessWidget {
  const _QueueSegmentedTabs({
    required this.active,
    required this.pendingLabel,
    required this.answeredLabel,
    required this.onChanged,
  });

  final _QueueFilterTab active;
  final String pendingLabel;
  final String answeredLabel;
  final ValueChanged<_QueueFilterTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FwColors.surface,
        borderRadius: FwRadius.cardAll,
        border: Border.all(color: FwColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FwSpacing.s1),
        child: Row(
          children: [
            _SegmentTabButton(
              label: pendingLabel,
              selected: active == _QueueFilterTab.pending,
              onTap: () => onChanged(_QueueFilterTab.pending),
            ),
            const SizedBox(width: FwSpacing.s1),
            _SegmentTabButton(
              label: answeredLabel,
              selected: active == _QueueFilterTab.answered,
              onTap: () => onChanged(_QueueFilterTab.answered),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentTabButton extends StatelessWidget {
  const _SegmentTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: FwRadius.controlAll,
        child: Container(
          constraints: const BoxConstraints(minHeight: FwSpacing.touchTarget),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? FwColors.sprout : Colors.transparent,
            borderRadius: FwRadius.controlAll,
          ),
          padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s3),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: selected ? FwColors.forest : FwColors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyQueueView extends StatelessWidget {
  const _EmptyQueueView({required this.isPendingTab, required this.onRefresh});

  final bool isPendingTab;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final title = isPendingTab
        ? l10n.e02EmptyPendingTitle
        : l10n.e02EmptyAnsweredTitle;
    final body = isPendingTab
        ? l10n.e02EmptyPendingBody
        : l10n.e02EmptyAnsweredBody;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(FwSpacing.s6),
      children: [
        const SizedBox(height: FwSpacing.s6),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: FwColors.fieldTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPendingTab ? Icons.check : Icons.inbox_outlined,
              color: FwColors.field,
              size: 40,
            ),
          ),
        ),
        const SizedBox(height: FwSpacing.s4),
        Text(title, textAlign: TextAlign.center, style: textTheme.titleLarge),
        const SizedBox(height: FwSpacing.s2),
        Text(
          body,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: FwColors.inkMuted),
        ),
        const SizedBox(height: FwSpacing.s4),
        Center(
          child: OutlinedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.f04Refresh),
          ),
        ),
      ],
    );
  }
}
