import 'dart:async';

/// What the app reads from an incoming push: only ids, never text from the
/// server (the banner text comes from the ARB files).
class PushPayload {
  const PushPayload({this.caseId, this.notificationId});

  factory PushPayload.fromData(Map<String, dynamic> data) => PushPayload(
    caseId: _id(data['caseId']),
    notificationId: _id(data['notificationId']),
  );

  /// Accepts only UUID-shaped ids so a payload can never inject a route.
  static String? _id(Object? value) {
    if (value is! String) return null;
    final ok = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);
    return ok ? value : null;
  }

  final String? caseId;
  final String? notificationId;
}

/// The push provider as the app sees it (FCM in the app, a fake in tests,
/// a no-op under USE_MOCKS or without Firebase settings).
abstract interface class PushMessaging {
  /// Asks for permission to show notifications (Android 13+ / iOS).
  /// Returns false when denied; never throws.
  Future<bool> requestPermission();

  Future<String?> getToken();

  /// Invalidates this device's token at the provider, so pushes already
  /// addressed to it stop arriving even if the server still has it.
  Future<void> deleteToken();

  Stream<String> get onTokenRefresh;

  /// Pushes received while the app is in the foreground.
  Stream<PushPayload> get onForegroundMessage;

  /// Taps on a system notification while the app was in the background.
  Stream<PushPayload> get onOpenedApp;

  /// The push whose tap launched the app from terminated, if any.
  Future<PushPayload?> initialMessage();
}

class NoopPushMessaging implements PushMessaging {
  const NoopPushMessaging();

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> getToken() async => null;

  @override
  Future<void> deleteToken() async {}

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Stream<PushPayload> get onForegroundMessage => const Stream.empty();

  @override
  Stream<PushPayload> get onOpenedApp => const Stream.empty();

  @override
  Future<PushPayload?> initialMessage() async => null;
}
