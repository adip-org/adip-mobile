import 'dart:async';

import 'package:adip_mobile/features/notifications/data/push/local_banner.dart';
import 'package:adip_mobile/features/notifications/data/push/push_messaging.dart';

/// Scriptable FCM stand-in.
class FakePushMessaging implements PushMessaging {
  bool permissionGranted = true;
  String? token = 'fcm-token-1';
  PushPayload? initial;
  int deleteCalls = 0;
  int permissionRequests = 0;
  final log = <String>[];

  final tokenRefresh = StreamController<String>.broadcast();
  final foreground = StreamController<PushPayload>.broadcast();
  final opened = StreamController<PushPayload>.broadcast();

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<String?> getToken() async => token;

  @override
  Future<void> deleteToken() async {
    deleteCalls++;
    log.add('fcm-delete');
  }

  @override
  Stream<String> get onTokenRefresh => tokenRefresh.stream;

  @override
  Stream<PushPayload> get onForegroundMessage => foreground.stream;

  @override
  Stream<PushPayload> get onOpenedApp => opened.stream;

  @override
  Future<PushPayload?> initialMessage() async => initial;
}

class ShownBanner {
  const ShownBanner(this.id, this.title, this.body, this.payload);
  final int id;
  final String title;
  final String body;
  final String? payload;
}

class FakeLocalBanner implements LocalBanner {
  final shown = <ShownBanner>[];
  String? channelName;
  String? launch;
  void Function(String? payload)? onTap;

  @override
  Future<void> initialize({
    required String channelName,
    required String channelDescription,
    required void Function(String? payload) onTap,
  }) async {
    this.channelName = channelName;
    this.onTap = onTap;
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async => shown.add(ShownBanner(id, title, body, payload));

  @override
  Future<String?> launchPayload() async => launch;
}
