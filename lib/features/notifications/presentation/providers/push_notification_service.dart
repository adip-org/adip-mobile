import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../../../../app/router.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/session/sign_out_hooks.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../data/push/firebase_push_messaging.dart';
import '../../data/push/local_banner.dart';
import '../../data/push/push_messaging.dart';
import 'inbox_provider.dart';
import 'notification_providers.dart';
import 'unread_badge_provider.dart';

/// True when main() started Firebase. Tests and USE_MOCKS leave it false.
final pushAvailableProvider = Provider<bool>((ref) => false);

final pushMessagingProvider = Provider<PushMessaging>((ref) {
  final config = ref.watch(appConfigProvider);
  final available = ref.watch(pushAvailableProvider);
  return !config.useMocks && available
      ? FirebasePushMessaging()
      : const NoopPushMessaging();
});

final localBannerProvider = Provider<LocalBanner>((ref) {
  final config = ref.watch(appConfigProvider);
  final available = ref.watch(pushAvailableProvider);
  return !config.useMocks && available
      ? FlutterLocalBanner()
      : const NoopLocalBanner();
});

/// Platform name sent with the token (OpenAPI DeviceTokenRegistration).
final pushPlatformProvider = Provider<String>((ref) {
  if (kIsWeb) return 'web';
  return defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
});

/// Navigation used when a push is tapped (replaced in tests).
final pushNavigatorProvider = Provider<void Function(String path)>(
  (ref) =>
      (path) => ref.read(routerProvider).go(path),
);

final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  final service = PushNotificationService(ref);
  ref.onDispose(service.dispose);
  return service;
});

/// OS push for expert replies (CR-004).
///
/// - Registers the FCM token after a farmer signs in and when FCM refreshes it.
/// - Before sign-out (while still authenticated) deletes the token on the
///   server, then at FCM. On a 401 or an account switch it deletes the token
///   at FCM, which also invalidates the server copy. A later user on the same
///   phone never receives the previous user's pushes.
/// - Foreground push: a local banner, then the inbox and badge refresh.
/// - Tapping a push (background or terminated) opens /cases/:caseId.
class PushNotificationService {
  PushNotificationService(this._ref);

  final Ref _ref;
  final _subs = <StreamSubscription<Object?>>[];
  bool _started = false;
  SignOutHooks? _hooks;
  bool _disposed = false;

  /// Token last registered on the server for the current user.
  String? _registeredToken;

  /// Set by the sign-out hook so the user change does not delete twice.
  bool _cleanedForSignOut = false;

  /// A tapped push that arrived before the farmer was signed in.
  String? _pendingCaseId;

  PushMessaging get _messaging => _ref.read(pushMessagingProvider);

  Future<void> start() async {
    if (_started) return;
    _started = true;
    final l10n = _l10n();
    try {
      await _ref
          .read(localBannerProvider)
          .initialize(
            channelName: l10n.pushChannelName,
            channelDescription: l10n.pushChannelDescription,
            onTap: (payload) => openCase(payload),
          );
    } on Object {
      // No banner on this platform; system notifications still work.
    }
    final hooks = _ref.read(signOutHooksProvider)..add(_beforeSignOut);
    _hooks = hooks;
    _subs
      ..add(_messaging.onForegroundMessage.listen(_onForeground))
      ..add(_messaging.onOpenedApp.listen((p) => openCase(p.caseId)))
      ..add(_messaging.onTokenRefresh.listen(_onTokenRefresh));
    _ref.listen<AuthUser?>(
      activeUserProvider,
      (prev, next) => unawaited(_onUserChanged(prev, next)),
      fireImmediately: true,
    );
    try {
      final initial = await _messaging.initialMessage();
      if (initial?.caseId != null) openCase(initial!.caseId);
      final launch = await _ref.read(localBannerProvider).launchPayload();
      if (launch != null) openCase(launch);
    } on Object {
      // Launch details are optional.
    }
  }

  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
    _hooks?.remove(_beforeSignOut);
  }

  Future<void> _onUserChanged(AuthUser? prev, AuthUser? next) async {
    if (prev != null && prev.id != next?.id) {
      // Sign-out, 401 expiry or account switch.
      _registeredToken = null;
      if (_cleanedForSignOut) {
        _cleanedForSignOut = false;
      } else {
        await _safe(_messaging.deleteToken);
      }
    }
    if (next?.role == UserRole.farmer) {
      await _register(next!);
      final pending = _pendingCaseId;
      if (pending != null) {
        _pendingCaseId = null;
        openCase(pending);
      }
    }
  }

  Future<void> _register(AuthUser user, [String? token]) async {
    if (!await _messaging.requestPermission()) return;
    try {
      final value = token ?? await _messaging.getToken();
      if (value == null || value.isEmpty) return;
      if (_ref.read(activeUserProvider)?.id != user.id) return;
      // PUT is an idempotent upsert; it is not retried automatically.
      await _ref
          .read(notificationRepositoryProvider)
          .registerDeviceToken(
            value,
            platform: _ref.read(pushPlatformProvider),
          );
      if (_ref.read(activeUserProvider)?.id == user.id) {
        _registeredToken = value;
      }
    } on Object {
      // Offline or server down: the next sign-in or token refresh registers.
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    final user = _ref.read(activeUserProvider);
    if (user?.role != UserRole.farmer) return;
    await _register(user!, token);
  }

  /// Runs while the user is still signed in.
  Future<void> _beforeSignOut() async {
    final user = _ref.read(activeUserProvider);
    if (user?.role != UserRole.farmer) return;
    _cleanedForSignOut = true;
    final token = _registeredToken ?? await _safeValue(_messaging.getToken);
    _registeredToken = null;
    if (token != null) {
      await _safe(
        () => _ref
            .read(notificationRepositoryProvider)
            .unregisterDeviceToken(token),
      );
    }
    // Even if the server call failed, FCM stops delivering to this token.
    await _safe(_messaging.deleteToken);
  }

  Future<void> _onForeground(PushPayload payload) async {
    if (_ref.read(activeUserProvider)?.role != UserRole.farmer) return;
    final l10n = _l10n();
    await _safe(
      () => _ref
          .read(localBannerProvider)
          .show(
            id:
                (payload.notificationId ?? payload.caseId ?? '').hashCode &
                0x7fffffff,
            title: l10n.pushReplyTitle,
            body: l10n.pushReplyBody,
            payload: payload.caseId,
          ),
    );
    _refreshInbox();
  }

  /// Opens the case for a tapped push (banner or system notification).
  void openCase(String? caseId) {
    final id = PushPayload.fromData({'caseId': caseId}).caseId;
    if (id == null) return;
    if (_ref.read(activeUserProvider)?.role != UserRole.farmer) {
      _pendingCaseId = id; // opened after sign-in (session restore)
      return;
    }
    _ref.read(pushNavigatorProvider)(Routes.caseDetailPath(id));
    _refreshInbox();
  }

  void _refreshInbox() {
    if (_disposed) return;
    // Fire and forget; a refresh that outlives the app scope is dropped.
    unawaited(
      _safe(() => _ref.read(unreadBadgeProvider.notifier).refresh(force: true)),
    );
    unawaited(_safe(() => _ref.read(inboxProvider.notifier).refresh()));
  }

  AppLocalizations _l10n() {
    final locale = _ref.read(localeProvider);
    try {
      return lookupAppLocalizations(locale);
    } on Object {
      return lookupAppLocalizations(const Locale('en'));
    }
  }

  static Future<void> _safe(Future<void> Function() fn) async {
    try {
      await fn();
    } on Object {
      // Best effort.
    }
  }

  static Future<T?> _safeValue<T>(Future<T?> Function() fn) async {
    try {
      return await fn();
    } on Object {
      return null;
    }
  }
}
