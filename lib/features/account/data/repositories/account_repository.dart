import '../models/account_profile.dart';

/// The signed-in user's own account (auth service). Throws `AppFailure`.
abstract interface class AccountRepository {
  /// GET /me/profile (F06 / E05).
  Future<AccountProfile> profile();

  /// PATCH /me/profile (F07 / E06). Absolute values, safe to repeat.
  /// Duplicate phone → AppFailure(conflict, code: PHONE_TAKEN).
  /// Bad fields → AppFailure(validation) with fieldErrors.
  Future<AccountProfile> updateProfile(ProfileUpdate changes);

  /// POST /me/password (F08 / E07). Wrong current password →
  /// AppFailure(validation, fieldErrors: {currentPassword: …}), never 401.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
