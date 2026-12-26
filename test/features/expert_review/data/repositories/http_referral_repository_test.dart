import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/expert_review/data/models/referral.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/http_referral_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'lists referrals and maps an unavailable service to AppFailure',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://example.test/v1'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/worker/referrals' &&
                options.queryParameters['limit'] == 20) {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'items': [
                      {
                        'id': '00000000-0000-4000-8000-000000000031',
                        'caseId': '00000000-0000-4000-8000-000000000021',
                        'woredaId': '00000000-0000-4000-8000-000000000011',
                        'createdAt': '2026-12-13T09:00:00.000Z',
                        'case': {
                          'id': '00000000-0000-4000-8000-000000000021',
                          'cropName': 'Maize',
                          'symptoms': 'Leaf spots',
                          'status': 'referred',
                          'photoId': null,
                          'referralPending': false,
                          'assessment': null,
                          'workerReply': null,
                          'createdAt': '2026-12-13T08:00:00.000Z',
                          'referredAt': null,
                        },
                      },
                    ],
                    'nextCursor': null,
                  },
                ),
              );
              return;
            }
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 503,
                  data: {},
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final repo = HttpReferralRepository(dio);
      final page = await repo.listReferrals();
      expect(page.items.single.cropName, 'Maize');
      expect(page.pendingCount, 1);

      expect(
        () => repo.listReferrals(limit: 5),
        throwsA(
          isA<AppFailure>().having(
            (f) => f.kind,
            'kind',
            FailureKind.unavailable,
          ),
        ),
      );
    },
  );

  test('sends the same idempotency key the caller provides', () async {
    String? sentKey;
    final dio = Dio(BaseOptions(baseUrl: 'http://example.test/v1'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          sentKey = options.headers['Idempotency-Key'] as String?;
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'id': '00000000-0000-4000-8000-000000000051',
                'action': 'advise',
                'message': 'Check the lower leaves.',
                'createdAt': '2026-12-13T12:00:00.000Z',
                'caseId': '00000000-0000-4000-8000-000000000021',
              },
            ),
          );
        },
      ),
    );
    final repo = HttpReferralRepository(dio);
    await repo.sendReply(
      '00000000-0000-4000-8000-000000000031',
      action: ReviewReplyAction.advise,
      message: 'Check the lower leaves.',
      idempotencyKey: 'reply-key-1',
    );
    expect(sentKey, 'reply-key-1');
  });
}
