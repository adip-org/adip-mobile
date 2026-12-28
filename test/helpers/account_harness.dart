import 'package:adip_mobile/app/router.dart';
import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/l10n/locale_provider.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/features/account/data/repositories/fake_account_repository.dart';
import 'package:adip_mobile/features/account/presentation/screens/account_screen.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:adip_mobile/features/notifications/data/repositories/fake_notification_repository.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/notification_providers.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth.dart';

/// Pumps the account screen (F06 / E05) for [user] with a signed-in session,
/// the given fake account repository, and placeholder routes for the tabs.
class AccountHarness {
  AccountHarness({AuthUser user = farmerA, FakeAccountRepository? account})
    : auth = ScriptedAuthRepository()
        ..meUser = user
        ..loginUser = user,
      account =
          account ??
          FakeAccountRepository(
            profile: user.role == UserRole.extensionWorker
                ? FakeAccountRepository.expertA
                : FakeAccountRepository.farmerA,
            delay: const Duration(milliseconds: 10),
          );

  final ScriptedAuthRepository auth;
  final FakeAccountRepository account;
  final tokens = MemoryTokenStorage();
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tokens.save(token: 'jwt', expiresAt: DateTime.utc(2030));

    final user = auth.meUser!;
    final router = GoRouter(
      initialLocation: user.role == UserRole.extensionWorker
          ? Routes.expertAccount
          : Routes.account,
      routes: [
        GoRoute(path: Routes.account, builder: (_, _) => const AccountScreen()),
        GoRoute(
          path: Routes.expertAccount,
          builder: (_, _) => const AccountScreen(),
        ),
        for (final path in [
          Routes.farmerHome,
          Routes.cases,
          Routes.newCase,
          Routes.notifications,
          Routes.expertHome,
          Routes.expertReferrals,
          Routes.expertReports,
          Routes.login,
        ])
          GoRoute(
            path: path,
            builder: (_, _) => Scaffold(body: Text('route:$path')),
          ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...authOverrides(auth, tokens, account: account),
          notificationRepositoryProvider.overrideWithValue(
            FakeNotificationRepository.empty(),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return MaterialApp.router(
              theme: FwTheme.light(),
              locale: ref.watch(localeProvider),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }

  /// Taps [finder] after scrolling it into view, then settles.
  static Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }
}
