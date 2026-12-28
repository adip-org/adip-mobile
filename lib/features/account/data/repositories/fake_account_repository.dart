import '../../../../core/network/app_failure.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/data/repositories/fake_auth_repository.dart';
import '../models/account_profile.dart';
import 'account_repository.dart';

/// Deterministic fake for mock mode and tests (fixture IDs from
/// docs/contracts/mobile-contracts.md §3). Same rules as the auth service:
/// workers cannot change their woreda; the current password must match.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository({
    AccountProfile? profile,
    this.delay = const Duration(milliseconds: 300),
    this.failWith,
    this.password = FakeAuthRepository.demoPassword,
  }) : _profile = profile ?? farmerA;

  /// Mock mode: show the profile of whoever signed in.
  factory FakeAccountRepository.forUser(AuthUser? user) =>
      FakeAccountRepository(
        profile: user?.role == UserRole.extensionWorker ? expertA : farmerA,
      );

  static const woredaA = WoredaRef(
    id: '00000000-0000-4000-8000-000000000011',
    name: "Ada'a",
    zone: 'East Shewa',
    region: 'Oromia',
  );
  static const woredaB = WoredaRef(
    id: '00000000-0000-4000-8000-000000000012',
    name: 'Dugda',
    zone: 'East Shewa',
    region: 'Oromia',
  );

  static const farmerA = AccountProfile(
    id: '00000000-0000-4000-8000-000000000001',
    role: UserRole.farmer,
    fullName: 'Demo Farmer A',
    phone: '+251900000001',
    staffId: null,
    woredas: [woredaA],
  );
  static const expertA = AccountProfile(
    id: '00000000-0000-4000-8000-000000000003',
    role: UserRole.extensionWorker,
    fullName: 'Demo Expert A',
    phone: '+251900000003',
    staffId: 'EW-DEMO-0003',
    woredas: [woredaA],
  );

  /// Phones that belong to other accounts (→ 409 PHONE_TAKEN).
  static const _takenPhones = {
    '+251900000001',
    '+251900000002',
    '+251900000003',
    '+251900000004',
  };

  /// Every call fails with this, to show error states.
  AppFailure? failWith;
  final Duration delay;
  String password;
  AccountProfile _profile;

  int profileCalls = 0;
  ProfileUpdate? lastUpdate;

  @override
  Future<AccountProfile> profile() async {
    profileCalls++;
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
    return _profile;
  }

  @override
  Future<AccountProfile> updateProfile(ProfileUpdate changes) async {
    lastUpdate = changes;
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
    if (changes.woredaId != null && _profile.role != UserRole.farmer) {
      throw const AppFailure(
        FailureKind.validation,
        code: 'VALIDATION_ERROR',
        fieldErrors: {
          'woredaId': ['Ask your office to change your woreda.'],
        },
      );
    }
    final phone = changes.phone;
    if (phone != null && phone != _profile.phone) {
      if (_takenPhones.contains(phone)) {
        throw const AppFailure(FailureKind.conflict, code: 'PHONE_TAKEN');
      }
    }
    final woreda = changes.woredaId == null
        ? null
        : _knownWoredas[changes.woredaId] ??
              WoredaRef(id: changes.woredaId!, name: changes.woredaId!);
    _profile = _profile.copyWith(
      fullName: changes.fullName?.trim(),
      phone: phone,
      woredas: woreda == null ? null : [woreda],
    );
    return _profile;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
    if (currentPassword != password) {
      throw const AppFailure(
        FailureKind.validation,
        code: 'VALIDATION_ERROR',
        fieldErrors: {
          'currentPassword': ['Your current password is incorrect.'],
        },
      );
    }
    password = newPassword;
  }

  /// Woredas with their zone and region names, from the mock area tree.
  static final Map<String, WoredaRef> _knownWoredas = {
    for (final region in FakeAuthRepository.areas[null]!)
      for (final zone in FakeAuthRepository.areas[region.id] ?? const [])
        for (final woreda in FakeAuthRepository.areas[zone.id] ?? const [])
          woreda.id: WoredaRef(
            id: woreda.id,
            name: woreda.name,
            zone: zone.name,
            region: region.name,
          ),
  };
}
