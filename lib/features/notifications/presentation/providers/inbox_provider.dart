import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../data/models/notification_models.dart';
import 'notification_providers.dart';
import 'unread_badge_provider.dart';

final inboxProvider = AsyncNotifierProvider<InboxController, NotificationPage>(
  InboxController.new,
  retry: (_, _) => null,
);

class InboxController extends AsyncNotifier<NotificationPage> {
  int _generation = 0;

  static const _empty = NotificationPage(
    items: [],
    nextCursor: null,
    unreadCount: 0,
  );

  @override
  Future<NotificationPage> build() async {
    final user = ref.watch(activeUserProvider);
    final generation = ++_generation;
    if (user?.role != UserRole.farmer) {
      return _empty;
    }
    return _load(generation, user!.id);
  }

  Future<void> refresh() async {
    final user = ref.read(activeUserProvider);
    if (user?.role != UserRole.farmer) {
      state = const AsyncData(_empty);
      return;
    }
    final generation = ++_generation;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(generation, user!.id));
  }

  static const pageSize = 20;

  /// Appends the next page of the inbox. Throws on failure and keeps what is
  /// loaded. A refresh or account change while loading drops the late page.
  Future<void> loadMore() async {
    final current = state.asData?.value;
    final cursor = current?.nextCursor;
    final userId = ref.read(activeUserProvider)?.id;
    if (current == null || cursor == null || cursor.isEmpty || userId == null) {
      return;
    }
    final generation = _generation;
    final page = await ref
        .read(notificationRepositoryProvider)
        .list(cursor: cursor, limit: pageSize);
    if (generation != _generation) return;
    if (ref.read(activeUserProvider)?.id != userId) return;
    final latest = state.asData?.value ?? current;
    final seen = {for (final n in latest.items) n.id};
    state = AsyncData(
      NotificationPage(
        items: [
          ...latest.items,
          for (final n in page.items)
            if (!seen.contains(n.id)) n,
        ],
        nextCursor: page.nextCursor,
        unreadCount: page.unreadCount,
      ),
    );
    ref.read(unreadBadgeProvider.notifier).applyCount(page.unreadCount);
  }

  Future<void> markRead(String notificationId) async {
    final current = state.asData?.value;
    final userId = ref.read(activeUserProvider)?.id;
    if (current == null || userId == null) return;
    final generation = _generation;
    final wasUnread = current.items.any(
      (item) => item.id == notificationId && item.isUnread,
    );
    final updated = await ref
        .read(notificationRepositoryProvider)
        .markRead(notificationId);
    if (generation != _generation) return;
    if (ref.read(activeUserProvider)?.id != userId) return;
    final items = [
      for (final item in current.items)
        if (item.id == updated.id) updated else item,
    ];
    final unread = wasUnread
        ? (current.unreadCount - 1).clamp(0, 1 << 30)
        : current.unreadCount;
    state = AsyncData(
      NotificationPage(
        items: items,
        nextCursor: current.nextCursor,
        unreadCount: unread,
      ),
    );
    ref.read(unreadBadgeProvider.notifier).applyCount(unread);
  }

  Future<NotificationPage> _load(int generation, String userId) async {
    final page = await ref
        .read(notificationRepositoryProvider)
        .list(limit: pageSize);
    if (generation != _generation ||
        ref.read(activeUserProvider)?.id != userId) {
      return _empty;
    }
    ref.read(unreadBadgeProvider.notifier).applyCount(page.unreadCount);
    return page;
  }
}
