import 'package:adip_mobile/features/notifications/data/models/notification_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NotificationPage parses the contract JSON', () {
    final page = NotificationPage.fromJson({
      'items': [
        {
          'id': '40000000-0000-4000-8000-000000000001',
          'caseId': '00000000-0000-4000-8000-000000000021',
          'message': 'Your crop report has received a reply.',
          'readAt': null,
          'createdAt': '2026-12-13T12:00:00.000Z',
        },
      ],
      'nextCursor': null,
      'unreadCount': 1,
    });

    expect(page.items, hasLength(1));
    expect(page.items.first.id, '40000000-0000-4000-8000-000000000001');
    expect(page.items.first.caseId, '00000000-0000-4000-8000-000000000021');
    expect(page.items.first.message, 'Your crop report has received a reply.');
    expect(page.items.first.readAt, isNull);
    expect(page.items.first.createdAt, DateTime.utc(2026, 12, 13, 12));
    expect(page.nextCursor, isNull);
    expect(page.unreadCount, 1);
  });
}
