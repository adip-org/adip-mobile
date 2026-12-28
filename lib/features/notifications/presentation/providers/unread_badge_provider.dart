import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import 'notification_providers.dart';

final unreadBadgeProvider = NotifierProvider<UnreadBadgeController, int>(
  UnreadBadgeController.new,
);

class UnreadBadgeController extends Notifier<int> {
  int _generation = 0;
  DateTime? _lastRefresh;

  @override
  int build() {
    final user = ref.watch(activeUserProvider);
    _generation++;
    _lastRefresh = null;
    if (user?.role == UserRole.farmer) {
      Future.microtask(() => refresh(force: true));
    }
    return 0;
  }

  void applyCount(int unreadCount) {
    if (ref.read(activeUserProvider)?.role != UserRole.farmer) return;
    state = unreadCount;
  }

  void clear() {
    _generation++;
    _lastRefresh = null;
    state = 0;
  }

  Future<void> refresh({bool force = false}) async {
    final user = ref.read(activeUserProvider);
    if (user?.role != UserRole.farmer) {
      clear();
      return;
    }

    final now = ref.read(clockProvider)();
    if (!force &&
        _lastRefresh != null &&
        now.difference(_lastRefresh!) < const Duration(seconds: 5)) {
      return;
    }

    final generation = _generation;
    final userId = user!.id;
    try {
      final page = await ref
          .read(notificationRepositoryProvider)
          .list(limit: 1);
      if (generation != _generation) return;
      if (ref.read(activeUserProvider)?.id != userId) return;
      _lastRefresh = now;
      state = page.unreadCount;
    } on Object {
      // Keep the last known count when the inbox cannot be reached.
    }
  }
}
