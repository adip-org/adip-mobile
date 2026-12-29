import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/notifications/data/repositories/http_notification_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late HttpNotificationRepository repo;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://notifications.test/v1'));
    adapter = DioAdapter(dio: dio);
    repo = HttpNotificationRepository(dio);
  });

  test('list parses items, cursor, and unreadCount', () async {
    adapter.onGet(
      '/notifications',
      (server) => server.reply(200, {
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
      }),
    );

    final page = await repo.list();
    expect(page.items, hasLength(1));
    expect(page.unreadCount, 1);
    expect(page.items.first.readAt, isNull);
  });

  test('registerDeviceToken PUTs the token and platform', () async {
    adapter.onPut(
      '/notifications/device-tokens',
      (server) => server.reply(204, null),
      data: {'token': 'fcm:abc/1', 'platform': 'android'},
    );
    await repo.registerDeviceToken('fcm:abc/1', platform: 'android');
  });

  test('unregisterDeviceToken DELETEs the URL-encoded token', () async {
    adapter.onDelete(
      '/notifications/device-tokens/fcm%3Aabc%2F1',
      (server) => server.reply(204, null),
    );
    await repo.unregisterDeviceToken('fcm:abc/1');
  });

  test('a device-token failure becomes an AppFailure', () async {
    adapter.onPut(
      '/notifications/device-tokens',
      (server) => server.reply(503, {
        'statusCode': 503,
        'code': 'SERVICE_UNAVAILABLE',
        'message': 'x',
        'requestId': 'r',
      }),
      data: Matchers.any,
    );
    await expectLater(
      repo.registerDeviceToken('t', platform: 'android'),
      throwsA(isA<AppFailure>()),
    );
  });

  test('markRead posts to the notification read route', () async {
    adapter.onPost(
      '/notifications/40000000-0000-4000-8000-000000000001/read',
      (server) => server.reply(200, {
        'id': '40000000-0000-4000-8000-000000000001',
        'caseId': '00000000-0000-4000-8000-000000000021',
        'message': 'Your crop report has received a reply.',
        'readAt': '2026-12-13T12:05:00.000Z',
        'createdAt': '2026-12-13T12:00:00.000Z',
      }),
    );

    final item = await repo.markRead('40000000-0000-4000-8000-000000000001');
    expect(item.readAt, DateTime.utc(2026, 12, 13, 12, 5));
  });

  test('list maps 503 to unavailable', () async {
    adapter.onGet(
      '/notifications',
      (server) => server.reply(503, {'statusCode': 503, 'code': 'UNAVAILABLE'}),
    );

    await expectLater(
      repo.list(),
      throwsA(
        isA<AppFailure>().having(
          (e) => e.kind,
          'kind',
          FailureKind.unavailable,
        ),
      ),
    );
  });
}
