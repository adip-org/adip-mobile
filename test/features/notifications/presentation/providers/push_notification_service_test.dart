import 'package:adip_mobile/core/config/app_config.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/core/network/dio_factory.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/notifications/data/push/local_banner.dart';
import 'package:adip_mobile/features/notifications/data/push/push_messaging.dart';
import 'package:adip_mobile/features/notifications/data/repositories/fake_notification_repository.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/notification_providers.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/push_notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_push.dart';

const caseId = '00000000-0000-4000-8000-000000000021';
const noteId = '40000000-0000-4000-8000-000000000001';

const farmerB = AuthUser(
  id: '00000000-0000-4000-8000-000000000002',
  role: UserRole.farmer,
  woredaIds: ['00000000-0000-4000-8000-000000000012'],
);

/// Records the order of server calls next to the FCM fake's log.
class _Repo extends FakeNotificationRepository {
  _Repo(this.log) : super(items: const []);
  final List<String> log;
  AppFailure? deviceFailure;

  @override
  Future<void> registerDeviceToken(
    String token, {
    required String platform,
  }) async {
    if (deviceFailure != null) throw deviceFailure!;
    log.add('server-put:$token');
    await super.registerDeviceToken(token, platform: platform);
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    log.add('server-delete:$token');
    await super.unregisterDeviceToken(token);
  }
}

/// Token storage that logs when sign-out clears the session.
class _Tokens extends MemoryTokenStorage {
  _Tokens(this.log);
  final List<String> log;

  @override
  Future<void> clear() async {
    log.add('token-cleared');
    await super.clear();
  }
}

class _Harness {
  _Harness({AuthUser? user = farmerA, bool signedIn = true}) {
    auth.meUser = user;
    auth.loginUser = user;
    tokens = _Tokens(messaging.log);
    repo = _Repo(messaging.log);
    _signedIn = signedIn;
  }

  final auth = ScriptedAuthRepository();
  final messaging = FakePushMessaging();
  final banner = FakeLocalBanner();
  final opened = <String>[];
  late final _Tokens tokens;
  late final _Repo repo;
  late final bool _signedIn;
  late final ProviderContainer c;

  Future<void> start() async {
    if (_signedIn) {
      await tokens.save(token: 'jwt', expiresAt: DateTime.utc(2030));
    }
    c = ProviderContainer(
      overrides: [
        ...authOverrides(auth, tokens),
        notificationRepositoryProvider.overrideWithValue(repo),
        pushMessagingProvider.overrideWithValue(messaging),
        localBannerProvider.overrideWithValue(banner),
        pushNavigatorProvider.overrideWithValue(opened.add),
      ],
    );
    addTearDown(c.dispose);
    await c.read(pushNotificationServiceProvider).start();
    await pumpEventQueue();
  }
}

void main() {
  test(
    'a signed-in farmer asks for permission and registers the token',
    () async {
      final h = _Harness();
      await h.start();

      expect(h.c.read(sessionProvider), isA<Authenticated>());
      expect(h.messaging.permissionRequests, 1);
      expect(h.repo.deviceTokens, {'fcm-token-1': 'android'});
      expect(h.banner.channelName, 'Expert replies');
    },
  );

  test('denied permission registers nothing and does not throw', () async {
    final h = _Harness()..messaging.permissionGranted = false;
    await h.start();
    expect(h.repo.deviceTokens, isEmpty);
  });

  test('an extension worker never registers a push token', () async {
    final h = _Harness(user: expertA);
    await h.start();
    expect(h.messaging.permissionRequests, 0);
    expect(h.repo.deviceTokens, isEmpty);
  });

  test(
    'a registration failure is swallowed (retried on next sign-in)',
    () async {
      final h = _Harness();
      h.repo.deviceFailure = const AppFailure.unavailable();
      await h.start();
      expect(h.repo.deviceTokens, isEmpty);
    },
  );

  test('a refreshed FCM token is registered', () async {
    final h = _Harness();
    await h.start();
    h.messaging.tokenRefresh.add('fcm-token-2');
    await pumpEventQueue();
    expect(
      h.repo.deviceTokens.keys,
      containsAll(['fcm-token-1', 'fcm-token-2']),
    );
  });

  test(
    'sign-out deletes the token on the server, then at FCM, before the session token is cleared',
    () async {
      final h = _Harness();
      await h.start();
      h.messaging.log.clear();

      await h.c.read(sessionProvider.notifier).signOut();
      await pumpEventQueue();

      expect(h.messaging.log, [
        'server-delete:fcm-token-1',
        'fcm-delete',
        'token-cleared',
      ]);
      expect(h.repo.deviceTokens, isEmpty);
      expect(h.messaging.deleteCalls, 1);
    },
  );

  test('a 401 session expiry deletes the token at FCM', () async {
    final h = _Harness();
    await h.start();

    h.c.read(unauthorizedRelayProvider).handler!();
    await pumpEventQueue();

    expect(h.c.read(sessionProvider), isA<SignedOut>());
    expect(h.messaging.deleteCalls, 1);
  });

  test('an account switch re-registers for the new farmer only', () async {
    final h = _Harness();
    await h.start();
    h.c.read(unauthorizedRelayProvider).handler!(); // A's session ends
    await pumpEventQueue();
    h.messaging.token = 'fcm-token-b';
    h.auth.loginUser = farmerB;

    await h.c
        .read(sessionProvider.notifier)
        .login(phone: '900000002', password: 'test-pass');
    await pumpEventQueue();

    expect(h.messaging.deleteCalls, 1);
    expect(h.messaging.log.last, 'server-put:fcm-token-b');
  });

  test(
    'a foreground push shows a localized banner and refreshes the inbox',
    () async {
      final h = _Harness();
      await h.start();
      final listsBefore = h.repo.listCalls;

      h.messaging.foreground.add(
        const PushPayload(caseId: caseId, notificationId: noteId),
      );
      await pumpEventQueue();

      expect(h.banner.shown, hasLength(1));
      expect(h.banner.shown.single.title, 'Expert replied');
      expect(h.banner.shown.single.body, 'Your crop report has a reply.');
      expect(h.banner.shown.single.payload, caseId);
      expect(h.repo.listCalls, greaterThan(listsBefore));
    },
  );

  test('tapping a push (background or banner) opens the case', () async {
    final h = _Harness();
    await h.start();

    h.messaging.opened.add(const PushPayload(caseId: caseId));
    await pumpEventQueue();
    h.banner.onTap!(caseId);
    h.banner.onTap!('../../expert/reports'); // not an id: ignored

    expect(h.opened, ['/cases/$caseId', '/cases/$caseId']);
  });

  test(
    'a push that launched the app opens the case once the session restores',
    () async {
      final h = _Harness()
        ..messaging.initial = const PushPayload(caseId: caseId);
      await h.start();
      expect(h.opened, ['/cases/$caseId']);
    },
  );

  test('a push tapped while signed out opens after sign-in', () async {
    final h = _Harness(signedIn: false);
    await h.start();
    h.messaging.opened.add(const PushPayload(caseId: caseId));
    await pumpEventQueue();
    expect(h.opened, isEmpty);

    await h.c
        .read(sessionProvider.notifier)
        .login(phone: '900000001', password: 'test-pass');
    await pumpEventQueue();
    expect(h.opened, ['/cases/$caseId']);
  });

  test('USE_MOCKS or no Firebase gives the no-op push implementations', () {
    final mock = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            appEnv: 'test',
            useMocks: true,
            authBaseUrl: 'a',
            cropBaseUrl: 'c',
            reviewBaseUrl: 'r',
            notificationBaseUrl: 'n',
            reportBaseUrl: 'p',
          ),
        ),
        pushAvailableProvider.overrideWithValue(true),
      ],
    );
    addTearDown(mock.dispose);
    expect(mock.read(pushMessagingProvider), isA<NoopPushMessaging>());
    expect(mock.read(localBannerProvider), isA<NoopLocalBanner>());

    final noFirebase = ProviderContainer(
      overrides: [appConfigProvider.overrideWithValue(testConfig)],
    );
    addTearDown(noFirebase.dispose);
    expect(noFirebase.read(pushMessagingProvider), isA<NoopPushMessaging>());
  });
}
