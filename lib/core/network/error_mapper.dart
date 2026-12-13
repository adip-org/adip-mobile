import 'package:dio/dio.dart';

import 'app_failure.dart';

/// Maps a Dio error to an [AppFailure] using the API error envelope
/// `{statusCode, code, message, fieldErrors?, requestId}`.
AppFailure mapDioError(Object error) {
  if (error is AppFailure) return error;
  if (error is! DioException) return const AppFailure.unknown();

  final response = error.response;
  if (response == null) {
    // Timeout, no connection, DNS: never a reason to sign out.
    return const AppFailure.unavailable();
  }

  final body = response.data;
  String? code;
  String? message;
  String? requestId;
  var fieldErrors = const <String, List<String>>{};
  if (body is Map) {
    code = body['code'] as String?;
    message = body['message'] as String?;
    requestId = body['requestId'] as String?;
    final raw = body['fieldErrors'];
    if (raw is Map) {
      fieldErrors = {
        for (final entry in raw.entries)
          entry.key as String: [
            for (final m in entry.value as List) m as String,
          ],
      };
    }
  }

  final kind = switch (response.statusCode) {
    400 => FailureKind.validation,
    401 => FailureKind.unauthorized,
    403 => FailureKind.forbidden,
    404 => FailureKind.notFound,
    409 => FailureKind.conflict,
    413 => FailureKind.tooLarge,
    415 => FailureKind.unsupportedMedia,
    429 => FailureKind.rateLimited,
    502 || 503 || 504 => FailureKind.unavailable,
    _ => FailureKind.unknown,
  };
  return AppFailure(
    kind,
    code: code,
    message: message,
    fieldErrors: fieldErrors,
    requestId: requestId,
  );
}
