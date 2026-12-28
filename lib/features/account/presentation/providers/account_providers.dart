import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/network/dio_factory.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../data/models/account_profile.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/fake_account_repository.dart';
import '../../data/repositories/http_account_repository.dart';

/// Real or fake account repository (`USE_MOCKS`). Rebuilt when a different
/// account signs in, not when the same account's woredas change.
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.useMocks) {
    return HttpAccountRepository(ref.watch(authDioProvider));
  }
  final who = ref.watch(
    activeUserProvider.select((u) => (id: u?.id, role: u?.role)),
  );
  return FakeAccountRepository.forUser(
    who.id == null
        ? null
        : AuthUser(id: who.id!, role: who.role!, woredaIds: const []),
  );
});

/// F06 / E05: the signed-in user's profile, with save and password actions.
final accountProfileProvider =
    AsyncNotifierProvider<AccountProfileController, AccountProfile>(
      AccountProfileController.new,
    );

class AccountProfileController extends AsyncNotifier<AccountProfile> {
  AccountRepository get _repo => ref.read(accountRepositoryProvider);

  @override
  Future<AccountProfile> build() {
    // A different account (or sign-out) starts from a fresh profile.
    ref.watch(activeUserProvider.select((u) => u?.id));
    return ref.watch(accountRepositoryProvider).profile();
  }

  /// Error state → "Retry".
  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repo.profile);
  }

  /// F07 / E06 "Save changes". Returns null on success, or the failure to show.
  /// The sheet keeps the typed values on failure; nothing is retried blindly.
  Future<AppFailure?> save(ProfileUpdate changes) async {
    if (changes.isEmpty) return null;
    try {
      final updated = await _repo.updateProfile(changes);
      state = AsyncData(updated);
      // A farmer's woreda decides where new reports go: refresh /me so the
      // rest of the app (new report defaults, lists) follows.
      if (changes.woredaId != null) {
        await ref.read(sessionProvider.notifier).refreshUser();
      }
      return null;
    } on AppFailure catch (f) {
      return f;
    }
  }

  /// F08 / E07 "Update password". Returns null on success, or the failure.
  Future<AppFailure?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _repo.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return null;
    } on AppFailure catch (f) {
      return f;
    }
  }
}
