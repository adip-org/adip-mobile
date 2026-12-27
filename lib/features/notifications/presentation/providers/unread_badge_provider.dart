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
    ref.listen<SessionState>(sessionProvider, (previous, next) {
      if (next is Authenticated && next.user.role == UserRole.farmer) {
        refresh(force: true);
      } else if (next is SignedOut) {
        clear();
      }
    });
    Future.microtask(() => refresh(force: true));
    return 0;
  }

  void applyCount(int unreadCount) {
    if (ref.read(sessionProvider) is SignedOut) return;
    state = unreadCount;
  }

  void clear() {
    _generation++;
    _lastRefresh = null;
    state = 0;
  }

  Future<void> refresh({bool force = false}) async {
    final session = ref.read(sessionProvider);
    if (session is SignedOut) {
      clear();
      return;
    }
    if (session is Authenticated && session.user.role != UserRole.farmer) {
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
    try {
      final page = await ref
          .read(notificationRepositoryProvider)
          .list(limit: 1);
      if (generation != _generation) return;
      if (ref.read(sessionProvider) is SignedOut) return;
      _lastRefresh = now;
      state = page.unreadCount;
    } on Object {
      // Keep the last known count when the inbox cannot be reached.
    }
  }
}
