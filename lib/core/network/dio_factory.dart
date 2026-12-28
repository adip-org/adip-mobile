import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';

/// Called once when an authenticated request gets 401 (token expired/revoked).
typedef UnauthorizedHandler = void Function();

/// Holds the session's 401 handler. The session provider registers itself here,
/// so the network layer never imports a feature.
class UnauthorizedRelay {
  UnauthorizedHandler? handler;
  void notify() => handler?.call();
}

final unauthorizedRelayProvider = Provider<UnauthorizedRelay>(
  (ref) => UnauthorizedRelay(),
);

/// Builds the Dio client for one backend service.
/// Timeouts: connect 10 s, normal 30 s (photo uploads override to 90 s per request).
Dio createServiceDio({
  required String baseUrl,
  required TokenStorage tokens,
  UnauthorizedHandler? onUnauthorized,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );
  dio.interceptors.add(_AuthInterceptor(tokens, onUnauthorized));
  return dio;
}

/// Adds `Authorization: Bearer` when a token exists. On 401 for a request that
/// carried a token, tells the session once. Never retries, never logs bodies.
class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._tokens, this._onUnauthorized);

  final TokenStorage _tokens;
  final UnauthorizedHandler? _onUnauthorized;
  static const _skipAuth = 'fw.skipAuth';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[_skipAuth] != true) {
      final token = await _tokens.readToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final hadToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && hadToken) _onUnauthorized?.call();
    handler.next(err);
  }
}

/// Request option for public endpoints (login): do not attach a token.
Options publicRequest() => Options(extra: {_AuthInterceptor._skipAuth: true});

/// Dio for the auth service (3001).
final authDioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  return createServiceDio(
    baseUrl: config.authBaseUrl,
    tokens: ref.watch(tokenStorageProvider),
    onUnauthorized: ref.watch(unauthorizedRelayProvider).notify,
  );
});

/// Dio for the crop reporting service (3002).
final cropDioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  return createServiceDio(
    baseUrl: config.cropBaseUrl,
    tokens: ref.watch(tokenStorageProvider),
    onUnauthorized: ref.watch(unauthorizedRelayProvider).notify,
  );
});

/// Dio for the expert-review service (3004).
final reviewDioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  return createServiceDio(
    baseUrl: config.reviewBaseUrl,
    tokens: ref.watch(tokenStorageProvider),
    onUnauthorized: ref.watch(unauthorizedRelayProvider).notify,
  );
});

/// Dio for the notifications service (3005).
final notificationDioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  return createServiceDio(
    baseUrl: config.notificationBaseUrl,
    tokens: ref.watch(tokenStorageProvider),
    onUnauthorized: ref.watch(unauthorizedRelayProvider).notify,
  );
});

/// Dio for the report management service (3006).
final reportDioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  return createServiceDio(
    baseUrl: config.reportBaseUrl,
    tokens: ref.watch(tokenStorageProvider),
    onUnauthorized: ref.watch(unauthorizedRelayProvider).notify,
  );
});
