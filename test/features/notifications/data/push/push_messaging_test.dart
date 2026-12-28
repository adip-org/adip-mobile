import 'package:adip_mobile/features/notifications/data/push/push_messaging.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const caseId = '00000000-0000-4000-8000-000000000021';

  test('reads caseId and notificationId from the push data', () {
    final p = PushPayload.fromData({
      'caseId': caseId,
      'notificationId': '40000000-0000-4000-8000-000000000001',
    });
    expect(p.caseId, caseId);
    expect(p.notificationId, '40000000-0000-4000-8000-000000000001');
  });

  test('drops anything that is not a UUID (no route injection)', () {
    final p = PushPayload.fromData({
      'caseId': '../expert/reports',
      'notificationId': 42,
    });
    expect(p.caseId, isNull);
    expect(p.notificationId, isNull);
  });

  test('the no-op messaging never asks, registers or delivers', () async {
    const m = NoopPushMessaging();
    expect(await m.requestPermission(), isFalse);
    expect(await m.getToken(), isNull);
    expect(await m.initialMessage(), isNull);
    expect(await m.onForegroundMessage.isEmpty, isTrue);
    await m.deleteToken();
  });
}
