import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/core/network/dio_factory.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  late ScriptedAuthRepository repo;
  late MemoryTokenStorage tokens;
  late ProviderContainer container;

  Future<SessionState> settle() async {
    container.read(sessionProvider);
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return container.read(sessionProvider);
  }

  setUp(() {
    repo = ScriptedAuthRepository();
    tokens = MemoryTokenStorage();
    container = ProviderContainer(overrides: authOverrides(repo, tokens));
    addTearDown(container.dispose);
  });

  group('startup (A00)', () {
    test('no stored token → signed out', () async {
      expect(
        await settle(),
        isA<SignedOut>().having((s) => s.expired, 'expired', false),
      );
    });

    test('valid stored token → authenticated through /me', () async {
      await tokens.save(
        token: 't',
        expiresAt: fixedNow.add(const Duration(minutes: 30)),
      );
      final state = await settle();
      expect(
        state,
        isA<Authenticated>().having((s) => s.user, 'user', farmerA),
      );
    });

    test(
      'token past its expiry → cleared, signed out as expired, no /me call',
      () async {
        await tokens.save(
          token: 't',
          expiresAt: fixedNow.subtract(const Duration(seconds: 1)),
        );
        repo.meFailure = const AppFailure.unknown(); // would fail if called
        expect(
          await settle(),
          isA<SignedOut>().having((s) => s.expired, 'expired', true),
        );
        expect(await tokens.readToken(), isNull);
      },
    );

    test('/me 401 → cleared and expired', () async {
      await tokens.save(
        token: 't',
        expiresAt: fixedNow.add(const Duration(minutes: 5)),
      );
      repo.meFailure = const AppFailure(FailureKind.unauthorized);
      expect(
        await settle(),
        isA<SignedOut>().having((s) => s.expired, 'expired', true),
      );
      expect(await tokens.readToken(), isNull);
    });

    test(
      'network failure → A00-retry, token kept (offline is not a logout)',
      () async {
        await tokens.save(
          token: 't',
          expiresAt: fixedNow.add(const Duration(minutes: 5)),
        );
        repo.meFailure = const AppFailure.unavailable();
        expect(await settle(), isA<SessionCheckFailed>());
        expect(await tokens.readToken(), 't');

        repo.meFailure = null;
        await container.read(sessionProvider.notifier).retry();
        expect(container.read(sessionProvider), isA<Authenticated>());
      },
    );
  });

  group('login (A01)', () {
    test(
      'success stores the token with its expiry and authenticates',
      () async {
        await settle();
        final failure = await container
            .read(sessionProvider.notifier)
            .login(phone: ' 0900000001 ', password: 'pw');

        expect(failure, isNull);
        expect(container.read(sessionProvider), isA<Authenticated>());
        expect(await tokens.readToken(), 'token-1');
        expect(
          await tokens.readExpiry(),
          fixedNow.add(const Duration(hours: 1)),
        );
      },
    );

    test(
      'wrong credentials return the failure and keep the user signed out',
      () async {
        await settle();
        repo.loginFailure = const AppFailure(
          FailureKind.unauthorized,
          code: 'INVALID_CREDENTIALS',
        );

        final failure = await container
            .read(sessionProvider.notifier)
            .login(phone: '0900000001', password: 'x');

        expect(failure?.code, 'INVALID_CREDENTIALS');
        expect(container.read(sessionProvider), isA<SignedOut>());
        expect(await tokens.readToken(), isNull);
      },
    );

    test('an unknown role is refused and nothing is stored', () async {
      await settle();
      repo.loginUser = const AuthUser(
        id: 'x',
        role: UserRole.unknown,
        woredaIds: [],
      );

      final failure = await container
          .read(sessionProvider.notifier)
          .login(phone: '0900000001', password: 'pw');

      expect(failure?.kind, FailureKind.forbidden);
      expect(await tokens.readToken(), isNull);
    });
  });

  group('sign out and expiry', () {
    test(
      'sign out clears the token even when the server is unreachable',
      () async {
        await settle();
        await container
            .read(sessionProvider.notifier)
            .login(phone: '0900000001', password: 'pw');
        repo.logoutFailure = const AppFailure.unavailable();

        await container.read(sessionProvider.notifier).signOut();

        expect(container.read(sessionProvider), isA<SignedOut>());
        expect(await tokens.readToken(), isNull);
        expect(repo.logoutCalls, 1);
      },
    );

    test(
      'a 401 from any service while signed in expires the session once',
      () async {
        await settle();
        await container
            .read(sessionProvider.notifier)
            .login(phone: '0900000001', password: 'pw');
        final relay = container.read(unauthorizedRelayProvider);

        relay.notify();
        relay.notify();
        await Future<void>.delayed(Duration.zero);

        expect(
          container.read(sessionProvider),
          isA<SignedOut>().having((s) => s.expired, 'expired', true),
        );
        expect(await tokens.readToken(), isNull);
      },
    );
  });
}
