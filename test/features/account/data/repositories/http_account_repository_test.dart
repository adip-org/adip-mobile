import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/core/network/dio_factory.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/account/data/models/account_profile.dart';
import 'package:adip_mobile/features/account/data/repositories/http_account_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  const farmerJson = {
    'id': '00000000-0000-4000-8000-000000000001',
    'role': 'farmer',
    'fullName': 'Demo Farmer A',
    'phone': '+251900000001',
    'staffId': null,
    'woredas': [
      {'id': '00000000-0000-4000-8000-000000000011', 'name': "Ada'a"},
    ],
  };

  late MemoryTokenStorage tokens;
  late DioAdapter adapter;
  late HttpAccountRepository repo;
  var unauthorizedCalls = 0;

  Map<String, Object?> error(int status, String code, [Object? fields]) => {
    'statusCode': status,
    'code': code,
    'message': 'x',
    'requestId': 'r1',
    'fieldErrors': ?fields,
  };

  setUp(() async {
    tokens = MemoryTokenStorage();
    await tokens.save(token: 'jwt-1', expiresAt: DateTime.utc(2030));
    unauthorizedCalls = 0;
    final dio = createServiceDio(
      baseUrl: 'http://auth.test/v1',
      tokens: tokens,
      onUnauthorized: () => unauthorizedCalls++,
    );
    adapter = DioAdapter(dio: dio);
    repo = HttpAccountRepository(dio);
  });

  test(
    'GET /me/profile sends the bearer token and parses the profile',
    () async {
      adapter.onGet(
        '/me/profile',
        (server) => server.reply(200, farmerJson),
        headers: {'Authorization': 'Bearer jwt-1'},
      );

      final profile = await repo.profile();

      expect(profile.fullName, 'Demo Farmer A');
      expect(profile.woredas.single.name, "Ada'a");
    },
  );

  test('PATCH /me/profile sends only the changed fields', () async {
    adapter.onPatch(
      '/me/profile',
      (server) => server.reply(200, {...farmerJson, 'fullName': 'Almaz B.'}),
      data: {'fullName': 'Almaz B.'},
    );

    final profile = await repo.updateProfile(
      const ProfileUpdate(fullName: ' Almaz B. '),
    );

    expect(profile.fullName, 'Almaz B.');
  });

  test('a taken phone becomes conflict/PHONE_TAKEN', () async {
    adapter.onPatch(
      '/me/profile',
      (server) => server.reply(409, error(409, 'PHONE_TAKEN')),
      data: Matchers.any,
    );

    await expectLater(
      repo.updateProfile(const ProfileUpdate(phone: '+251900000002')),
      throwsA(
        isA<AppFailure>()
            .having((f) => f.kind, 'kind', FailureKind.conflict)
            .having((f) => f.code, 'code', 'PHONE_TAKEN'),
      ),
    );
  });

  test(
    'a wrong current password is a field error and does not end the session',
    () async {
      adapter.onPost(
        '/me/password',
        (server) => server.reply(
          400,
          error(400, 'VALIDATION_ERROR', {
            'currentPassword': ['Your current password is incorrect.'],
          }),
        ),
        data: {'currentPassword': 'wrong', 'newPassword': 'new-password-1'},
      );

      await expectLater(
        repo.changePassword(
          currentPassword: 'wrong',
          newPassword: 'new-password-1',
        ),
        throwsA(
          isA<AppFailure>()
              .having((f) => f.kind, 'kind', FailureKind.validation)
              .having(
                (f) => f.fieldErrors.keys,
                'fields',
                contains('currentPassword'),
              ),
        ),
      );
      expect(unauthorizedCalls, 0);
    },
  );

  test('POST /me/password succeeds on 204', () async {
    adapter.onPost(
      '/me/password',
      (server) => server.reply(204, null),
      data: Matchers.any,
    );

    await repo.changePassword(
      currentPassword: 'old-password',
      newPassword: 'new-password-1',
    );
  });

  test('a 401 on the profile goes to the shared session handler', () async {
    adapter.onGet(
      '/me/profile',
      (server) => server.reply(401, error(401, 'UNAUTHENTICATED')),
    );

    await expectLater(
      repo.profile(),
      throwsA(
        isA<AppFailure>().having(
          (f) => f.kind,
          'kind',
          FailureKind.unauthorized,
        ),
      ),
    );
    expect(unauthorizedCalls, 1);
  });

  test('a 503 becomes unavailable (retryable)', () async {
    adapter.onGet(
      '/me/profile',
      (server) => server.reply(503, error(503, 'SERVICE_UNAVAILABLE')),
    );

    await expectLater(
      repo.profile(),
      throwsA(
        isA<AppFailure>().having(
          (f) => f.kind,
          'kind',
          FailureKind.unavailable,
        ),
      ),
    );
  });
}
