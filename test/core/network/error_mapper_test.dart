import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/core/network/error_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _response(int status, [Object? body]) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  test('reads code, requestId and fieldErrors from the error envelope', () {
    final failure = mapDioError(
      _response(400, {
        'statusCode': 400,
        'code': 'VALIDATION_ERROR',
        'message': 'Check the highlighted fields.',
        'fieldErrors': {
          'phone': ['phone must be longer than or equal to 1 characters'],
        },
        'requestId': 'rid-1',
      }),
    );

    expect(failure.kind, FailureKind.validation);
    expect(failure.code, 'VALIDATION_ERROR');
    expect(failure.requestId, 'rid-1');
    expect(failure.fieldErrors.keys, ['phone']);
  });

  test('maps each documented status to its failure kind', () {
    const expected = {
      401: FailureKind.unauthorized,
      403: FailureKind.forbidden,
      404: FailureKind.notFound,
      409: FailureKind.conflict,
      413: FailureKind.tooLarge,
      415: FailureKind.unsupportedMedia,
      429: FailureKind.rateLimited,
      503: FailureKind.unavailable,
      500: FailureKind.unknown,
    };
    expected.forEach((status, kind) {
      expect(mapDioError(_response(status)).kind, kind, reason: 'HTTP $status');
    });
  });

  test('a timeout or lost connection is unavailable, never unauthorized', () {
    final timeout = DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: DioExceptionType.connectionTimeout,
    );
    expect(mapDioError(timeout).kind, FailureKind.unavailable);
  });
}
