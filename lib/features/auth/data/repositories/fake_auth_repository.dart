import '../../../../core/network/app_failure.dart';
import '../models/auth_models.dart';
import 'auth_repository.dart';

/// Deterministic fake for mock mode and tests. Uses the shared fixture IDs
/// (docs/contracts/mobile-contracts.md §3). Demo phones 0900000001–0900000004,
/// password `demo-password`.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.delay = const Duration(milliseconds: 300),
    this.failWith,
  });

  /// Every call fails with this, to show error states.
  final AppFailure? failWith;
  final Duration delay;

  static const demoPassword = 'demo-password';
  static const farmerA = AuthUser(
    id: '00000000-0000-4000-8000-000000000001',
    role: UserRole.farmer,
    woredaIds: ['00000000-0000-4000-8000-000000000011'],
  );
  static const expertA = AuthUser(
    id: '00000000-0000-4000-8000-000000000003',
    role: UserRole.extensionWorker,
    woredaIds: ['00000000-0000-4000-8000-000000000011'],
  );
  static const _byPhoneDigits = {'900000001': farmerA, '900000003': expertA};

  AuthUser? _signedIn;

  @override
  Future<AuthSession> login({
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final key = digits.length >= 9
        ? digits.substring(digits.length - 9)
        : digits;
    final user = _byPhoneDigits[key];
    if (user == null || password != demoPassword) {
      throw const AppFailure(
        FailureKind.unauthorized,
        code: 'INVALID_CREDENTIALS',
      );
    }
    _signedIn = user;
    return AuthSession(
      accessToken: 'mock-token-${user.id}',
      expiresIn: 3600,
      user: user,
    );
  }

  @override
  Future<AuthUser> currentUser() async {
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
    return _signedIn ?? farmerA;
  }

  @override
  Future<void> logout() async {
    _signedIn = null;
  }

  /// A real slice of the hierarchy (same IDs as the backend seed):
  /// Oromia › East Shewa › Ada'a / Dugda (the fixture woredas) and
  /// Amhara › South Wello › Argoba / Tenta.
  static const areas = <String?, List<AdminArea>>{
    null: [
      AdminArea(
        id: '16863569-2931-48f4-b336-4dc8d9d4ae12',
        name: 'Amhara',
        level: AreaLevel.region,
      ),
      AdminArea(
        id: '267e9320-3530-47db-a701-c29a1ce0e0da',
        name: 'Oromia',
        level: AreaLevel.region,
      ),
    ],
    '267e9320-3530-47db-a701-c29a1ce0e0da': [
      AdminArea(
        id: '3bc5fd7d-f1e7-4e95-abbd-435ed032c802',
        name: 'East Shewa',
        level: AreaLevel.zone,
      ),
    ],
    '16863569-2931-48f4-b336-4dc8d9d4ae12': [
      AdminArea(
        id: '0eb14004-93a4-4db6-a44d-ec375876fd95',
        name: 'South Wello',
        level: AreaLevel.zone,
      ),
    ],
    '3bc5fd7d-f1e7-4e95-abbd-435ed032c802': [
      AdminArea(
        id: '00000000-0000-4000-8000-000000000011',
        name: "Ada'a",
        level: AreaLevel.woreda,
      ),
      AdminArea(
        id: '00000000-0000-4000-8000-000000000012',
        name: 'Dugda',
        level: AreaLevel.woreda,
      ),
    ],
    '0eb14004-93a4-4db6-a44d-ec375876fd95': [
      AdminArea(
        id: '4867c9b6-8f7e-4afd-b3bf-0bec047a9dec',
        name: 'Argoba',
        level: AreaLevel.woreda,
      ),
      AdminArea(
        id: '09f52ab0-365e-4e67-937e-711c2bfcd328',
        name: 'Tenta',
        level: AreaLevel.woreda,
      ),
    ],
  };

  @override
  Future<List<AdminArea>> listAreas({String? parentId}) async {
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
    return areas[parentId] ?? const [];
  }

  @override
  Future<AuthSession> registerFarmer(SignUpInput input) async {
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
    final user = AuthUser(
      id: '00000000-0000-4000-8000-000000000091',
      role: UserRole.farmer,
      woredaIds: [input.woredaId],
    );
    _signedIn = user;
    return AuthSession(
      accessToken: 'mock-token-new-farmer',
      expiresIn: 3600,
      user: user,
    );
  }

  @override
  Future<void> registerExtensionWorker(SignUpInput input) async {
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
  }

  /// Mock reset code (CR-010). Requesting always succeeds generically,
  /// like the real API; confirming needs this code.
  static const demoResetCode = '123456';

  @override
  Future<void> requestPasswordReset({required String phone}) async {
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> confirmPasswordReset({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    await Future<void>.delayed(delay);
    if (failWith != null) throw failWith!;
    if (code != demoResetCode) {
      throw const AppFailure(
        FailureKind.unauthorized,
        code: 'INVALID_RESET_CODE',
      );
    }
  }
}
