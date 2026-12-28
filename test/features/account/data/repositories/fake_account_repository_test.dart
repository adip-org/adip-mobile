import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/account/data/models/account_profile.dart';
import 'package:adip_mobile/features/account/data/repositories/fake_account_repository.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FakeAccountRepository repo({AccountProfile? profile}) =>
      FakeAccountRepository(profile: profile, delay: Duration.zero);

  test('mock mode shows the signed-in role', () async {
    const worker = AuthUser(
      id: '00000000-0000-4000-8000-000000000003',
      role: UserRole.extensionWorker,
      woredaIds: [],
    );
    final p = await FakeAccountRepository.forUser(worker).profile();
    expect(p.staffId, 'EW-DEMO-0003');
  });

  test(
    'a farmer moves woreda; the name comes from the mock area tree',
    () async {
      final r = repo();
      final p = await r.updateProfile(
        const ProfileUpdate(woredaId: '00000000-0000-4000-8000-000000000012'),
      );
      expect(p.woredas.single.name, 'Dugda');
    },
  );

  test('a worker cannot change woreda', () async {
    final r = repo(profile: FakeAccountRepository.expertA);
    await expectLater(
      r.updateProfile(const ProfileUpdate(woredaId: 'x')),
      throwsA(
        isA<AppFailure>().having((f) => f.fieldErrors.keys, 'fields', [
          'woredaId',
        ]),
      ),
    );
  });

  test('another demo phone is taken', () async {
    await expectLater(
      repo().updateProfile(const ProfileUpdate(phone: '+251900000002')),
      throwsA(isA<AppFailure>().having((f) => f.code, 'code', 'PHONE_TAKEN')),
    );
  });

  test('the password changes only with the right current password', () async {
    final r = repo();
    await expectLater(
      r.changePassword(currentPassword: 'nope', newPassword: 'x' * 8),
      throwsA(isA<AppFailure>()),
    );
    await r.changePassword(
      currentPassword: 'demo-password',
      newPassword: 'new-password-1',
    );
    expect(r.password, 'new-password-1');
  });
}
