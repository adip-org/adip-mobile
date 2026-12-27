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
    ref.listen<SessionState>(sessionProvider, (previous, next) {
      if (next is SignedOut) {
        _generation++;
        state = const AsyncData(_empty);
      } else if (previous is SignedOut &&
          next is Authenticated &&
          next.user.role == UserRole.farmer) {
        ref.invalidateSelf();
      }
    });
    return _load();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> markRead(String notificationId) async {
    final current = state.asData?.value;
    if (current == null) return;
    final generation = _generation;
    final updated = await ref
        .read(notificationRepositoryProvider)
        .markRead(notificationId);
    if (generation != _generation) return;
    if (ref.read(sessionProvider) is SignedOut) return;
    final items = [
      for (final item in current.items)
        if (item.id == updated.id) updated else item,
    ];
    final unread = items.where((item) => item.isUnread).length;
    state = AsyncData(
      NotificationPage(
        items: items,
        nextCursor: current.nextCursor,
        unreadCount: unread,
      ),
    );
    ref.read(unreadBadgeProvider.notifier).applyCount(unread);
  }

  Future<NotificationPage> _load() async {
    final generation = _generation;
    final page = await ref.read(notificationRepositoryProvider).list();
    if (generation != _generation || ref.read(sessionProvider) is SignedOut) {
      return _empty;
    }
    ref.read(unreadBadgeProvider.notifier).applyCount(page.unreadCount);
    return page;
  }
}
