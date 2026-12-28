import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/dio_factory.dart';
import '../../data/repositories/fake_notification_repository.dart';
import '../../data/repositories/http_notification_repository.dart';
import '../../data/repositories/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.useMocks
      ? FakeNotificationRepository.withUnread()
      : HttpNotificationRepository(ref.watch(notificationDioProvider));
});
