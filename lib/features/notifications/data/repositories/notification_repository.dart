import '../models/notification_models.dart';

abstract interface class NotificationRepository {
  Future<NotificationPage> list({String? cursor, int limit = 20});
  Future<FarmerNotification> markRead(String notificationId);
}
