import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/core/network/dio_factory.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:adip_mobile/features/auth/data/repositories/http_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  const farmerA = '00000000-0000-4000-8000-000000000001';
  const sessionJson = {
    'accessToken': 'jwt-1',
    'expiresIn': 3600,
    'user': {'id': farmerA, 'role': 'farmer', 'woredaIds': <String>[]},
  };

  late MemoryTokenStorage tokens;
  late DioAdapter adapter;
  late HttpAuthRepository repo;
  var unauthorizedCalls = 0;

  setUp(() {
    tokens = MemoryTokenStorage();
    unauthorizedCalls = 0;
    final dio = createServiceDio(
      baseUrl: 'http://auth.test/v1',
      tokens: tokens,
      onUnauthorized: () => unauthorizedCalls++,
    );
    adapter = DioAdapter(dio: dio);
    repo = HttpAuthRepository(dio);
  });

  test('login posts phone and password and parses the session', () async {
    adapter.onPost(
      '/auth/login/password',
      (server) => server.reply(200, sessionJson),
      data: {'phone': '0900000001', 'password': 'pw'},
    );

    final session = await repo.login(phone: '0900000001', password: 'pw');

    expect(session.accessToken, 'jwt-1');
    expect(session.user.role, UserRole.farmer);
  });

  test(
    'wrong credentials become unauthorized/INVALID_CREDENTIALS without a session reset',
    () async {
      await tokens.save(token: 'old', expiresAt: DateTime.utc(2030));
      adapter.onPost(
        '/auth/login/password',
        (server) => server.reply(401, {
          'statusCode': 401,
          'code': 'INVALID_CREDENTIALS',
          'message': 'Phone number or password is incorrect.',
          'requestId': 'r1',
        }),
        data: Matchers.any,
      );

      await expectLater(
        repo.login(phone: '0900000001', password: 'bad'),
        throwsA(
          isA<AppFailure>()
              .having((f) => f.kind, 'kind', FailureKind.unauthorized)
              .having((f) => f.code, 'code', 'INVALID_CREDENTIALS'),
        ),
      );
      // Login is public: no token is attached, so a 401 here is not "session expired".
      expect(unauthorizedCalls, 0);
    },
  );

  test('GET /me sends the stored bearer token', () async {
    await tokens.save(token: 'jwt-1', expiresAt: DateTime.utc(2030));
    adapter.onGet(
      '/me',
      (server) => server.reply(200, sessionJson['user']),
      headers: {'Authorization': 'Bearer jwt-1'},
    );

    final user = await repo.currentUser();

    expect(user.id, farmerA);
  });

  test('401 on /me with a token notifies the session exactly once', () async {
    await tokens.save(token: 'expired', expiresAt: DateTime.utc(2030));
    adapter.onGet(
      '/me',
      (server) =>
          server.reply(401, {'statusCode': 401, 'code': 'SESSION_EXPIRED'}),
    );

    await expectLater(repo.currentUser(), throwsA(isA<AppFailure>()));
    expect(unauthorizedCalls, 1);
  });
}
