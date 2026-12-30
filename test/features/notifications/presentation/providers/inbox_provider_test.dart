import 'dart:async';

import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/notifications/data/models/notification_models.dart';
import 'package:adip_mobile/features/notifications/data/repositories/notification_repository.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/inbox_provider.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/notification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';

FarmerNotification _notification(String id) => FarmerNotification(
  id: id,
  caseId: 'case-1',
  message: 'Your crop report has received a reply.',
  readAt: null,
  createdAt: DateTime.utc(2026, 12, 13),
);

/// Serves page 1 for a null cursor and [page2] for cursor '20', so a
/// refresh (which asks for page 1 again) behaves like the real API. The
/// unread badge also asks for one item; that read is answered separately
/// so it cannot consume a scripted page.
class _ScriptedNotificationRepository extends Fake
    implements NotificationRepository {
  _ScriptedNotificationRepository(this.page2);

  final Future<NotificationPage> Function() page2;
  final cursors = <String?>[];

  @override
  Future<NotificationPage> list({String? cursor, int limit = 20}) {
    if (limit == 1) {
      return Future.value(
        const NotificationPage(items: [], nextCursor: null, unreadCount: 2),
      );
    }
    cursors.add(cursor);
    if (cursor == null) {
      return Future.value(
        NotificationPage(
          items: [_notification('note-1'), _notification('note-2')],
          nextCursor: '20',
          unreadCount: 2,
        ),
      );
    }
    return page2();
  }
}

ProviderContainer _container(_ScriptedNotificationRepository repo) {
  final container = ProviderContainer.test(
    overrides: [
      activeUserProvider.overrideWithValue(farmerA),
      notificationRepositoryProvider.overrideWithValue(repo),
    ],
  );
  container.listen(inboxProvider, (_, _) {});
  return container;
}

List<String> _ids(ProviderContainer container) => [
  for (final item in container.read(inboxProvider).asData!.value.items)
    item.id,
];

void main() {
  group('InboxController.loadMore', () {
    test('appends page 2 in order and clears nextCursor', () async {
      final repo = _ScriptedNotificationRepository(
        () async => NotificationPage(
          items: [_notification('note-3'), _notification('note-4')],
          nextCursor: null,
          unreadCount: 4,
        ),
      );
      final container = _container(repo);

      final first = await container.read(inboxProvider.future);
      expect(first.items.map((n) => n.id), ['note-1', 'note-2']);
      expect(first.nextCursor, '20');

      await container.read(inboxProvider.notifier).loadMore();

      expect(repo.cursors, [null, '20']);
      expect(_ids(container), ['note-1', 'note-2', 'note-3', 'note-4']);
      final page = container.read(inboxProvider).asData!.value;
      expect(page.nextCursor, isNull);
      expect(page.unreadCount, 4);
    });

    test('a duplicate id on page 2 appears once', () async {
      final repo = _ScriptedNotificationRepository(
        () async => NotificationPage(
          items: [_notification('note-2'), _notification('note-3')],
          nextCursor: null,
          unreadCount: 3,
        ),
      );
      final container = _container(repo);
      await container.read(inboxProvider.future);

      await container.read(inboxProvider.notifier).loadMore();

      expect(_ids(container), ['note-1', 'note-2', 'note-3']);
    });

    test(
      'a throwing page 2 keeps page 1, keeps nextCursor and rethrows',
      () async {
        final repo = _ScriptedNotificationRepository(
          () async => throw const AppFailure(FailureKind.unavailable),
        );
        final container = _container(repo);
        await container.read(inboxProvider.future);

        await expectLater(
          container.read(inboxProvider.notifier).loadMore(),
          throwsA(isA<AppFailure>()),
        );

        expect(_ids(container), ['note-1', 'note-2']);
        expect(
          container.read(inboxProvider).asData!.value.nextCursor,
          '20',
        );
      },
    );

    test('refresh while page 2 is pending drops the late page', () async {
      final pending = Completer<NotificationPage>();
      final repo = _ScriptedNotificationRepository(() => pending.future);
      final container = _container(repo);
      await container.read(inboxProvider.future);

      final loadMore = container.read(inboxProvider.notifier).loadMore();
      expect(repo.cursors, [null, '20']);

      await container.read(inboxProvider.notifier).refresh();
      pending.complete(
        NotificationPage(
          items: [_notification('note-3')],
          nextCursor: null,
          unreadCount: 3,
        ),
      );
      await loadMore;

      expect(_ids(container), ['note-1', 'note-2']);
      expect(container.read(inboxProvider).asData!.value.nextCursor, '20');
    });
  });
}
