import '../models/auth_models.dart';

/// Auth service operations. Throws `AppFailure` on errors.
abstract interface class AuthRepository {
  /// POST /auth/login/password. Wrong credentials → AppFailure(unauthorized,
  /// code: INVALID_CREDENTIALS). Pending worker → AppFailure(forbidden,
  /// code: ACCOUNT_PENDING_APPROVAL).
  Future<AuthSession> login({required String phone, required String password});

  /// GET /me with the stored token.
  Future<AuthUser> currentUser();

  /// POST /auth/logout. Best effort: the client clears its session either way.
  Future<void> logout();

  /// GET /auth/areas (public): one level of region › zone › woreda.
  /// No [parentId] → regions; a region → its zones; a zone → its woredas.
  Future<List<AdminArea>> listAreas({String? parentId});

  /// POST /auth/register/farmer → signed-in session (A03 → A04).
  /// Duplicate phone → AppFailure(conflict, code: PHONE_TAKEN).
  Future<AuthSession> registerFarmer(SignUpInput input);

  /// POST /auth/register/extension-worker → account waits for approval (A05).
  Future<void> registerExtensionWorker(SignUpInput input);

  /// POST /auth/password-reset/request (CR-010). The server always answers
  /// generically; this never reveals whether the phone is registered.
  Future<void> requestPasswordReset({required String phone});

  /// POST /auth/password-reset/confirm (CR-010). A wrong/expired code →
  /// AppFailure(unauthorized, code: INVALID_RESET_CODE).
  Future<void> confirmPasswordReset({
    required String phone,
    required String code,
    required String newPassword,
  });
}
