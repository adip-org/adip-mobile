import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/notification_models.dart';
import 'notification_providers.dart';

final inboxProvider = AsyncNotifierProvider<InboxController, NotificationPage>(
  InboxController.new,
  retry: (_, _) => null,
);

class InboxController extends AsyncNotifier<NotificationPage> {
  @override
  Future<NotificationPage> build() {
    return ref.read(notificationRepositoryProvider).list();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(notificationRepositoryProvider).list(),
    );
  }

  Future<void> markRead(String notificationId) async {
    final current = state.asData?.value;
    if (current == null) return;
    final updated = await ref
        .read(notificationRepositoryProvider)
        .markRead(notificationId);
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
  }
}
