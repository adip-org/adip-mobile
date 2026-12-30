import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_centered_empty_state.dart';
import '../../../../core/widgets/fw_farmer_bottom_nav.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../core/widgets/fw_load_more.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/notification_models.dart';
import '../providers/inbox_provider.dart';
import '../providers/unread_badge_provider.dart';

enum _InboxFilter { all, unread }

/// F05 farmer notifications inbox.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _InboxFilter _filter = _InboxFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(unreadBadgeProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inbox = ref.watch(inboxProvider);
    final unreadCount = inbox.asData?.value.unreadCount ?? 0;
    ref.watch(unreadBadgeProvider);

    return Scaffold(
      backgroundColor: FwColors.mist,
      appBar: AppBar(
        backgroundColor: FwColors.mist,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(l10n.f05Title),
        actions: [
          if (unreadCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: FwSpacing.s4),
              child: Center(
                child: Text(
                  l10n.f05UnreadCount(unreadCount),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
                ),
              ),
            ),
        ],
      ),
      body: inbox.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Padding(
          padding: const EdgeInsets.all(FwSpacing.page),
          child: FwStateCard(
            title: l10n.f05LoadError,
            body: l10n.a01ErrorUnavailable,
            actionLabel: l10n.f05Retry,
            onAction: () => ref.read(inboxProvider.notifier).refresh(),
            icon: Icons.info_outline,
            isDanger: true,
          ),
        ),
        data: (page) => RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              ref.read(inboxProvider.notifier).refresh(),
              ref.read(unreadBadgeProvider.notifier).refresh(force: true),
            ]);
          },
          child: page.items.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 96),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 96).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: FwCenteredEmptyState(
                        icon: const Icon(Icons.notifications_none),
                        title: l10n.f05EmptyTitle,
                        body: l10n.f05EmptyBody,
                        actionLabel: l10n.f05ViewCases,
                        secondaryAction: true,
                        onAction: () => context.go(Routes.cases),
                      ),
                    ),
                  ),
                )
              : _InboxList(
                  page: page,
                  filter: _filter,
                  onFilter: (filter) => setState(() => _filter = filter),
                  onOpen: _open,
                  onLoadMore: ref.read(inboxProvider.notifier).loadMore,
                ),
        ),
      ),
      bottomNavigationBar: FwFarmerBottomNav(
        activeTab: FarmerNavTab.alerts,
        hasUnreadAlerts: unreadCount > 0,
        onHomeTap: () => context.go(Routes.farmerHome),
        onCasesTap: () => context.go(Routes.cases),
        onNewReportTap: () => context.push(Routes.newCase),
        onAlertsTap: () {},
        onAccountTap: () => context.go(Routes.account),
      ),
    );
  }

  Future<void> _open(FarmerNotification item) async {
    try {
      await ref.read(inboxProvider.notifier).markRead(item.id);
    } on Object {
      // Opening the case still works if mark-read fails.
    }
    if (!mounted) return;
    await context.push(Routes.caseDetailPath(item.caseId));
  }
}

class _InboxList extends StatelessWidget {
  const _InboxList({
    required this.page,
    required this.filter,
    required this.onFilter,
    required this.onOpen,
    required this.onLoadMore,
  });

  final NotificationPage page;
  final Future<void> Function() onLoadMore;
  final _InboxFilter filter;
  final ValueChanged<_InboxFilter> onFilter;
  final Future<void> Function(FarmerNotification item) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = filter == _InboxFilter.unread
        ? page.items.where((item) => item.isUnread).toList()
        : page.items;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        FwSpacing.page,
        FwSpacing.s3,
        FwSpacing.page,
        104,
      ),
      children: [
        Row(
          children: [
            _FilterChip(
              label: l10n.f05FilterAll,
              selected: filter == _InboxFilter.all,
              onTap: () => onFilter(_InboxFilter.all),
            ),
            const SizedBox(width: FwSpacing.s2),
            _FilterChip(
              label: l10n.f05FilterUnread(page.unreadCount),
              selected: filter == _InboxFilter.unread,
              onTap: () => onFilter(_InboxFilter.unread),
            ),
          ],
        ),
        const SizedBox(height: FwSpacing.s3),
        Text(
          l10n.f05Today,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: FwColors.inkSoft),
        ),
        const SizedBox(height: FwSpacing.s2),
        for (final item in items) ...[
          _NotificationRow(item: item, onTap: () => onOpen(item)),
          const SizedBox(height: FwSpacing.s2),
        ],
        if (page.nextCursor?.isNotEmpty ?? false)
          FwLoadMore(
            onLoadMore: onLoadMore,
            label: l10n.listLoadMore,
            errorLabel: l10n.listLoadMoreError,
          ),
        Text(
          l10n.f05Footer,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? FwColors.sprout : FwColors.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? FwColors.field : FwColors.line),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FwSpacing.s3,
            vertical: FwSpacing.s1,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: selected ? FwColors.forest : FwColors.inkMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.item, required this.onTap});

  final FarmerNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm().format(item.createdAt.toLocal());
    return Material(
      color: FwColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FwRadius.card),
        side: BorderSide(color: item.isUnread ? FwColors.field : FwColors.line),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FwRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(FwSpacing.s4),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: item.isUnread
                    ? FwColors.field
                    : FwColors.fieldTint,
                child: Icon(
                  Icons.chat_bubble_outline,
                  color: item.isUnread ? FwColors.surface : FwColors.field,
                ),
              ),
              const SizedBox(width: FwSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.f05ExpertReplied,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: item.isUnread
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                          ),
                        ),
                        if (item.isUnread)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: FwSpacing.s2,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: FwColors.sprout,
                              borderRadius: BorderRadius.circular(
                                FwRadius.pill,
                              ),
                              border: Border.all(color: FwColors.field),
                            ),
                            child: Text(
                              l10n.f05New,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: FwColors.forest),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      item.message,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: FwSpacing.s2),
              Column(
                children: [
                  Text(time, style: Theme.of(context).textTheme.labelSmall),
                  if (item.isUnread)
                    Semantics(
                      label: l10n.f05Unread,
                      child: Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(top: FwSpacing.s2),
                        decoration: const BoxDecoration(
                          color: FwColors.field,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
