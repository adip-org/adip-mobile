import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../../core/config/app_config.dart';
import 'push_messaging.dart';

/// Starts Firebase from the dart-define settings (no google-services.json).
/// Returns false, without throwing, when push is not configured or fails to
/// start, so the app always runs.
Future<bool> initializeFirebasePush(AppConfig config) async {
  if (config.useMocks || !config.pushConfigured) return false;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: config.firebaseApiKey,
          appId: config.firebaseAppId,
          projectId: config.firebaseProjectId,
          messagingSenderId: config.firebaseSenderId,
        ),
      );
    }
    // Android shows background pushes from the notification payload itself.
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: false,
          badge: true,
          sound: false,
        );
    return true;
  } on Object {
    return false;
  }
}

/// Uses FCM registration tokens: the backend sends with firebase-admin
/// multicast, which targets tokens. The newer FID API (register/onRegistered)
/// is off by default on Android and would turn the token API off, so the
/// token calls below are kept on purpose.
class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging([FirebaseMessaging? messaging])
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  @override
  Future<bool> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } on Object {
      return false;
    }
  }

  @override
  // ignore: deprecated_member_use
  Future<String?> getToken() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use
  Future<void> deleteToken() => _messaging.deleteToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<PushPayload> get onForegroundMessage =>
      FirebaseMessaging.onMessage.map((m) => PushPayload.fromData(m.data));

  @override
  Stream<PushPayload> get onOpenedApp => FirebaseMessaging.onMessageOpenedApp
      .map((m) => PushPayload.fromData(m.data));

  @override
  Future<PushPayload?> initialMessage() async {
    final m = await _messaging.getInitialMessage();
    return m == null ? null : PushPayload.fromData(m.data);
  }
}
