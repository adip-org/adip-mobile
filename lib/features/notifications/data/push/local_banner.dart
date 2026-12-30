import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Android channel for expert replies; the backend sends pushes on it too.
const expertRepliesChannelId = 'expert_replies';

/// Shows the foreground banner (FCM does not show one while the app is open).
abstract interface class LocalBanner {
  /// Creates the channel and wires taps. [onTap] gets the banner payload.
  Future<void> initialize({
    required String channelName,
    required String channelDescription,
    required void Function(String? payload) onTap,
  });

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  });

  /// Payload of the banner whose tap launched the app, if any.
  Future<String?> launchPayload();
}

class NoopLocalBanner implements LocalBanner {
  const NoopLocalBanner();

  @override
  Future<void> initialize({
    required String channelName,
    required String channelDescription,
    required void Function(String? payload) onTap,
  }) async {}

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {}

  @override
  Future<String?> launchPayload() async => null;
}

class FlutterLocalBanner implements LocalBanner {
  FlutterLocalBanner([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  String _channelName = 'Expert replies';
  String _channelDescription = '';

  @override
  Future<void> initialize({
    required String channelName,
    required String channelDescription,
    required void Function(String? payload) onTap,
  }) async {
    _channelName = channelName;
    _channelDescription = channelDescription;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) => onTap(r.payload),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          AndroidNotificationChannel(
            expertRepliesChannelId,
            channelName,
            description: channelDescription,
            importance: Importance.high,
          ),
        );
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) => _plugin.show(
    id: id,
    title: title,
    body: body,
    payload: payload,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        expertRepliesChannelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
    ),
  );

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    return details?.notificationResponse?.payload;
  }
}
