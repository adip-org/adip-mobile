import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Values from `--dart-define-from-file=config/dev.json` (see config/dev.example.json).
class AppConfig {
  const AppConfig({
    required this.appEnv,
    required this.useMocks,
    required this.authBaseUrl,
    required this.cropBaseUrl,
    required this.reviewBaseUrl,
    required this.notificationBaseUrl,
    required this.reportBaseUrl,
    this.firebaseApiKey = '',
    this.firebaseAppId = '',
    this.firebaseProjectId = '',
    this.firebaseSenderId = '',
  });

  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const mocks = String.fromEnvironment('USE_MOCKS', defaultValue: 'true');
    const host = 'http://10.0.2.2';
    return const AppConfig(
      appEnv: env,
      useMocks: mocks == 'true',
      authBaseUrl: String.fromEnvironment(
        'AUTH_BASE_URL',
        defaultValue: '$host:3001/v1',
      ),
      cropBaseUrl: String.fromEnvironment(
        'CROP_BASE_URL',
        defaultValue: '$host:3002/v1',
      ),
      reviewBaseUrl: String.fromEnvironment(
        'REVIEW_BASE_URL',
        defaultValue: '$host:3004/v1',
      ),
      notificationBaseUrl: String.fromEnvironment(
        'NOTIFICATION_BASE_URL',
        defaultValue: '$host:3005/v1',
      ),
      reportBaseUrl: String.fromEnvironment(
        'REPORT_BASE_URL',
        defaultValue: '$host:3006/v1',
      ),
      firebaseApiKey: String.fromEnvironment('FIREBASE_API_KEY'),
      firebaseAppId: String.fromEnvironment('FIREBASE_APP_ID'),
      firebaseProjectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
      firebaseSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    ).._assertSafeForRelease();
  }

  final String appEnv;
  final bool useMocks;
  final String authBaseUrl;
  final String cropBaseUrl;
  final String reviewBaseUrl;
  final String notificationBaseUrl;
  final String reportBaseUrl;

  /// Firebase client settings for OS push (CR-004). These are app
  /// identifiers, not secrets, but stay in the git-ignored config/dev.json.
  /// Leave them empty to run without push.
  final String firebaseApiKey;
  final String firebaseAppId;
  final String firebaseProjectId;
  final String firebaseSenderId;

  /// True when all Firebase values are set (push can start).
  bool get pushConfigured =>
      firebaseApiKey.isNotEmpty &&
      firebaseAppId.isNotEmpty &&
      firebaseProjectId.isNotEmpty &&
      firebaseSenderId.isNotEmpty;

  List<String> get serviceUrls => [
    authBaseUrl,
    cropBaseUrl,
    reviewBaseUrl,
    notificationBaseUrl,
    reportBaseUrl,
  ];

  /// Release builds must use HTTPS and real services.
  void _assertSafeForRelease() {
    if (!kReleaseMode) return;
    if (useMocks) throw StateError('USE_MOCKS must be false in release builds');
    if (serviceUrls.any((u) => !u.startsWith('https://'))) {
      throw StateError('Release builds require HTTPS service URLs');
    }
  }
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);
