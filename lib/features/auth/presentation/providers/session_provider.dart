import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/network/dio_factory.dart';
import '../../../../core/session/sign_out_hooks.dart';
import '../../../../core/storage/locale_store.dart';
import '../../../../core/storage/onboarding_store.dart';
import '../../../../core/storage/token_storage.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import '../../data/models/auth_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/fake_auth_repository.dart';
import '../../data/repositories/http_auth_repository.dart';

/// Session states. The router redirects on these; screens never decide the role.
sealed class SessionState {
  const SessionState();
}

/// Startup: checking the stored token (A00 splash).
class SessionInitializing extends SessionState {
  const SessionInitializing();
}

/// The session check failed for a non-auth reason (A00-retry). Token is kept.
class SessionCheckFailed extends SessionState {
  const SessionCheckFailed();
}

/// No session. [expired] shows the A01-expired message.
/// [needsLanguage] shows the first-launch language picker before onboarding.
/// [firstRun] is true on a device that has never seen onboarding (O1–O3).
class SignedOut extends SessionState {
  const SignedOut({
    this.expired = false,
    this.needsLanguage = false,
    this.firstRun = false,
  });
  final bool expired;
  final bool needsLanguage;
  final bool firstRun;
}

class Authenticated extends SessionState {
  const Authenticated(this.user, {this.welcome = false});
  final AuthUser user;

  /// True right after farmer sign-up: show A04 before the home screen.
  final bool welcome;
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.useMocks
      ? FakeAuthRepository()
      : HttpAuthRepository(ref.watch(authDioProvider));
});

/// Lets tests freeze time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

class SessionController extends Notifier<SessionState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);
  TokenStorage get _tokens => ref.read(tokenStorageProvider);

  @override
  SessionState build() {
    final relay = ref.read(unauthorizedRelayProvider)
      ..handler = _onUnauthorized;
    ref.onDispose(() => relay.handler = null);
    Future.microtask(_restore);
    return const SessionInitializing();
  }

  /// A00: restore a stored session through GET /me.
  Future<void> _restore() async {
    final token = await _tokens.readToken();
    if (token == null) {
      // First launch on this device: language picker -> onboarding -> sign-in.
      final savedLocale = await ref.read(localeStoreProvider).readCode();
      final seen = await ref.read(onboardingStoreProvider).isSeen();
      final needsLanguage =
          savedLocale == null || !supportedLanguageCodes.contains(savedLocale);
      state = SignedOut(needsLanguage: needsLanguage, firstRun: !seen);
      return;
    }
    final expiry = await _tokens.readExpiry();
    if (expiry != null && !expiry.isAfter(ref.read(clockProvider)())) {
      await _tokens.clear();
      state = const SignedOut(expired: true);
      return;
    }
    try {
      final user = await _repo.currentUser();
      state = _authenticatedOrSignedOut(user);
      if (state is SignedOut) await _tokens.clear();
    } on AppFailure catch (f) {
      if (f.kind == FailureKind.unauthorized) {
        await _tokens.clear();
        state = const SignedOut(expired: true);
      } else {
        // Offline or server down: keep the token, offer retry (A00-retry).
        state = const SessionCheckFailed();
      }
    }
  }

  /// First-launch language screen "Continue": save locale and move to onboarding (or login).
  Future<void> finishLanguageSelection(Locale locale) async {
    await ref.read(localeProvider.notifier).setLocale(locale);
    final current = state;
    if (current is SignedOut && current.needsLanguage) {
      state = SignedOut(expired: current.expired, firstRun: current.firstRun);
    }
  }

  /// O3 "Create an account" / "I already have an account": never show onboarding again.
  Future<void> finishOnboarding() async {
    await ref.read(onboardingStoreProvider).markSeen();
    final current = state;
    if (current is SignedOut && current.firstRun) {
      state = SignedOut(expired: current.expired);
    }
  }

  /// A00-retry → "Try again".
  Future<void> retry() async {
    state = const SessionInitializing();
    await _restore();
  }

  /// A01 → "Sign in". Returns null on success, or the failure to show.
  Future<AppFailure?> login({
    required String phone,
    required String password,
  }) async {
    try {
      final session = await _repo.login(
        phone: phone.trim(),
        password: password,
      );
      final next = _authenticatedOrSignedOut(session.user);
      if (next is! Authenticated) {
        return const AppFailure(
          FailureKind.forbidden,
          code: 'UNSUPPORTED_ROLE',
        );
      }
      final expiresAt = ref
          .read(clockProvider)()
          .add(Duration(seconds: session.expiresIn));
      await _tokens.save(token: session.accessToken, expiresAt: expiresAt);
      state = next;
      return null;
    } on AppFailure catch (f) {
      return f;
    }
  }

  /// A03 farmer sign-up: the server signs the new farmer in; show A04 next.
  Future<AppFailure?> registerFarmer(SignUpInput input) async {
    try {
      final session = await _repo.registerFarmer(input);
      final expiresAt = ref
          .read(clockProvider)()
          .add(Duration(seconds: session.expiresIn));
      await _tokens.save(token: session.accessToken, expiresAt: expiresAt);
      state = Authenticated(session.user, welcome: true);
      return null;
    } on AppFailure catch (f) {
      return f;
    }
  }

  /// A04 "Go to home".
  void dismissWelcome() {
    final current = state;
    if (current is Authenticated && current.welcome) {
      state = Authenticated(current.user);
    }
  }

  /// Re-reads GET /me after the user changed their own account (e.g. a farmer
  /// moved woreda). Best effort: on a non-auth failure the old user is kept;
  /// a 401 is handled by the shared unauthorized relay.
  Future<void> refreshUser() async {
    final current = state;
    if (current is! Authenticated) return;
    try {
      final user = await _repo.currentUser();
      final now = state;
      if (now is Authenticated && now.user.id == user.id) {
        state = _authenticatedOrSignedOut(user);
      }
    } on AppFailure {
      // Keep the current user; the next app start reads /me again.
    }
  }

  /// Sign out: works offline. The server calls are best effort.
  Future<void> signOut() async {
    // Still signed in here, so hooks can call the API (e.g. remove the push
    // token) before the token is cleared.
    await ref.read(signOutHooksProvider).runAll();
    try {
      await _repo.logout();
    } on AppFailure {
      // Logout is client cleanup; the token expires on its own.
    }
    await _tokens.clear();
    state = const SignedOut();
  }

  /// A protected request got 401: clear once and show "session expired".
  void _onUnauthorized() {
    if (state is! Authenticated) return;
    state = const SignedOut(expired: true);
    _tokens.clear();
  }

  SessionState _authenticatedOrSignedOut(AuthUser user) =>
      user.role == UserRole.unknown ? const SignedOut() : Authenticated(user);
}

/// One level of region › zone › woreda for the sign-up pickers.
/// `areasProvider(null)` → regions; `areasProvider(regionId)` → zones; etc.
final areasProvider = FutureProvider.autoDispose
    .family<List<AdminArea>, String?>(
      (ref, parentId) =>
          ref.watch(authRepositoryProvider).listAreas(parentId: parentId),
    );

/// Private data providers rebuild when sign-in, sign-out or expiry changes the account.
final activeUserProvider = Provider<AuthUser?>((ref) {
  final session = ref.watch(sessionProvider);
  return session is Authenticated ? session.user : null;
});
