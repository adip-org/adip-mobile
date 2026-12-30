import 'package:adip_mobile/core/config/app_config.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/core/storage/locale_store.dart';
import 'package:adip_mobile/core/storage/onboarding_store.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/account/data/repositories/account_repository.dart';
import 'package:adip_mobile/features/account/data/repositories/fake_account_repository.dart';
import 'package:adip_mobile/features/account/presentation/providers/account_providers.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:adip_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:adip_mobile/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

const testConfig = AppConfig(
  appEnv: 'test',
  useMocks: false,
  authBaseUrl: 'http://auth.test/v1',
  cropBaseUrl: 'http://crop.test/v1',
  reviewBaseUrl: 'http://review.test/v1',
  notificationBaseUrl: 'http://notifications.test/v1',
  reportBaseUrl: 'http://reports.test/v1',
);

const farmerA = AuthUser(
  id: '00000000-0000-4000-8000-000000000001',
  role: UserRole.farmer,
  woredaIds: ['00000000-0000-4000-8000-000000000011'],
);
const expertA = AuthUser(
  id: '00000000-0000-4000-8000-000000000003',
  role: UserRole.extensionWorker,
  woredaIds: ['00000000-0000-4000-8000-000000000011'],
);

/// Scriptable AuthRepository for provider and widget tests.
class ScriptedAuthRepository implements AuthRepository {
  AuthUser? loginUser = farmerA;
  AppFailure? loginFailure;
  AuthUser? meUser = farmerA;
  AppFailure? meFailure;
  AppFailure? logoutFailure;
  int loginCalls = 0;
  int logoutCalls = 0;
  int meCalls = 0;

  /// Region › zone › woreda data (same real slice as the mock repository).
  Map<String?, List<AdminArea>> areas = FakeAuthRepository.areas;
  AppFailure? registerFailure;
  SignUpInput? lastSignUp;
  String? lastSignUpRole;
  AppFailure? resetFailure;
  int resetRequestCalls = 0;
  int resetConfirmCalls = 0;
  String? lastResetPhone;

  @override
  Future<AuthSession> login({
    required String phone,
    required String password,
  }) async {
    loginCalls++;
    if (loginFailure != null) throw loginFailure!;
    return AuthSession(
      accessToken: 'token-$loginCalls',
      expiresIn: 3600,
      user: loginUser!,
    );
  }

  @override
  Future<AuthUser> currentUser() async {
    meCalls++;
    if (meFailure != null) throw meFailure!;
    return meUser!;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    if (logoutFailure != null) throw logoutFailure!;
  }

  @override
  Future<List<AdminArea>> listAreas({String? parentId}) async =>
      areas[parentId] ?? const [];

  @override
  Future<AuthSession> registerFarmer(SignUpInput input) async {
    lastSignUp = input;
    lastSignUpRole = 'farmer';
    if (registerFailure != null) throw registerFailure!;
    return AuthSession(
      accessToken: 'new-farmer-token',
      expiresIn: 3600,
      user: farmerA,
    );
  }

  @override
  Future<void> registerExtensionWorker(SignUpInput input) async {
    lastSignUp = input;
    lastSignUpRole = 'extension_worker';
    if (registerFailure != null) throw registerFailure!;
  }

  @override
  Future<void> requestPasswordReset({required String phone}) async {
    resetRequestCalls++;
    lastResetPhone = phone;
    if (resetFailure != null) throw resetFailure!;
  }

  @override
  Future<void> confirmPasswordReset({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    resetConfirmCalls++;
    lastResetPhone = phone;
    if (resetFailure != null) throw resetFailure!;
    if (code != FakeAuthRepository.demoResetCode) {
      throw const AppFailure(
        FailureKind.unauthorized,
        code: 'INVALID_RESET_CODE',
      );
    }
  }
}

final fixedNow = DateTime.utc(2026, 12, 13, 8);

/// Test overrides. Onboarding counts as already seen unless a store is passed.
List<Override> authOverrides(
  ScriptedAuthRepository repo,
  TokenStorage tokens, {
  OnboardingStore? onboarding,
  LocaleStore? localeStore,
  AccountRepository? account,
}) => [
  appConfigProvider.overrideWithValue(testConfig),
  localeStoreProvider.overrideWithValue(localeStore ?? MemoryLocaleStore('en')),
  onboardingStoreProvider.overrideWithValue(
    onboarding ?? MemoryOnboardingStore(seen: true),
  ),
  authRepositoryProvider.overrideWithValue(repo),
  accountRepositoryProvider.overrideWithValue(
    account ?? FakeAccountRepository(delay: Duration.zero),
  ),
  tokenStorageProvider.overrideWithValue(tokens),
  clockProvider.overrideWithValue(() => fixedNow),
];
