import '../models/notification_models.dart';

abstract interface class NotificationRepository {
  Future<NotificationPage> list({String? cursor, int limit = 20});
  Future<FarmerNotification> markRead(String notificationId);

  /// PUT /notifications/device-tokens (CR-004): register this device's FCM
  /// token for the signed-in farmer. Idempotent on the server.
  Future<void> registerDeviceToken(String token, {required String platform});

  /// DELETE /notifications/device-tokens/{token}: remove it on sign-out.
  Future<void> unregisterDeviceToken(String token);
}
