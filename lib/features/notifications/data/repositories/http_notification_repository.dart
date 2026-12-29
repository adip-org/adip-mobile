import 'package:dio/dio.dart';

import '../../../../core/network/error_mapper.dart';
import '../models/notification_models.dart';
import 'notification_repository.dart';

class HttpNotificationRepository implements NotificationRepository {
  HttpNotificationRepository(this._dio);

  final Dio _dio;

  @override
  Future<NotificationPage> list({String? cursor, int limit = 20}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/notifications',
        queryParameters: {'limit': limit, 'cursor': ?cursor},
      );
      return NotificationPage.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> registerDeviceToken(
    String token, {
    required String platform,
  }) async {
    try {
      await _dio.put<void>(
        '/notifications/device-tokens',
        data: {'token': token, 'platform': platform},
      );
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    try {
      await _dio.delete<void>(
        '/notifications/device-tokens/${Uri.encodeComponent(token)}',
      );
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<FarmerNotification> markRead(String notificationId) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/notifications/$notificationId/read',
      );
      return FarmerNotification.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }
}
