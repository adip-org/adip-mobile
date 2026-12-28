import 'package:adip_mobile/core/config/app_config.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/account/data/models/account_profile.dart';
import 'package:adip_mobile/features/account/data/repositories/fake_account_repository.dart';
import 'package:adip_mobile/features/account/data/repositories/http_account_repository.dart';
import 'package:adip_mobile/features/account/presentation/providers/account_providers.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  Future<ProviderContainer> signedIn({
    required FakeAccountRepository account,
    required ScriptedAuthRepository auth,
  }) async {
    final tokens = MemoryTokenStorage();
    await tokens.save(token: 'jwt', expiresAt: DateTime.utc(2030));
    final c = ProviderContainer(
      overrides: authOverrides(auth, tokens, account: account),
    );
    addTearDown(c.dispose);
    c.read(sessionProvider);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(sessionProvider), isA<Authenticated>());
    return c;
  }

  test('the real repository is used unless USE_MOCKS is on', () {
    final c = ProviderContainer(
      overrides: [appConfigProvider.overrideWithValue(testConfig)],
    );
    addTearDown(c.dispose);
    expect(c.read(accountRepositoryProvider), isA<HttpAccountRepository>());
  });

  test('saving a woreda refreshes the session user from /me', () async {
    final auth = ScriptedAuthRepository();
    final account = FakeAccountRepository(delay: Duration.zero);
    final c = await signedIn(account: account, auth: auth);
    await c.read(accountProfileProvider.future);
    final before = auth.meCalls;

    final failure = await c
        .read(accountProfileProvider.notifier)
        .save(
          const ProfileUpdate(woredaId: '00000000-0000-4000-8000-000000000012'),
        );

    expect(failure, isNull);
    expect(auth.meCalls, before + 1);
    expect(c.read(accountProfileProvider).value?.woredas.single.name, 'Dugda');
  });

  test('a name-only save does not re-read /me', () async {
    final auth = ScriptedAuthRepository();
    final c = await signedIn(
      account: FakeAccountRepository(delay: Duration.zero),
      auth: auth,
    );
    await c.read(accountProfileProvider.future);
    final before = auth.meCalls;

    await c
        .read(accountProfileProvider.notifier)
        .save(const ProfileUpdate(fullName: 'Almaz'));

    expect(auth.meCalls, before);
    expect(c.read(accountProfileProvider).value?.fullName, 'Almaz');
  });

  test('a failed save returns the failure and keeps the old profile', () async {
    final c = await signedIn(
      account: FakeAccountRepository(delay: Duration.zero),
      auth: ScriptedAuthRepository(),
    );
    await c.read(accountProfileProvider.future);

    final failure = await c
        .read(accountProfileProvider.notifier)
        .save(const ProfileUpdate(phone: '+251900000002'));

    expect(failure?.code, 'PHONE_TAKEN');
    expect(c.read(accountProfileProvider).value?.phone, '+251900000001');
  });
}
