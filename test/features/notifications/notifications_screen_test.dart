import 'package:adip_mobile/app/router.dart';
import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/notifications/data/repositories/fake_notification_repository.dart';
import 'package:adip_mobile/features/notifications/data/repositories/notification_repository.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/notification_providers.dart';
import 'package:adip_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth.dart';

Widget _wrap(NotificationRepository repo) {
  final router = GoRouter(
    initialLocation: Routes.notifications,
    routes: [
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: Routes.caseDetail,
        builder: (_, state) => Text('case:${state.pathParameters['id']}'),
      ),
      GoRoute(path: Routes.cases, builder: (_, _) => const Text('cases')),
      GoRoute(path: Routes.farmerHome, builder: (_, _) => const Text('home')),
    ],
  );
  return ProviderScope(
    overrides: [
      activeUserProvider.overrideWithValue(farmerA),
      notificationRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp.router(
      theme: FwTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void main() {
  testWidgets('F05 shows the empty inbox', (tester) async {
    await tester.pumpWidget(_wrap(FakeNotificationRepository.empty()));
    await tester.pumpAndSettle();
    expect(find.text('No notifications yet'), findsOneWidget);
    expect(find.text('View my cases'), findsOneWidget);
  });

  testWidgets('F05 shows a loaded unread reply', (tester) async {
    await tester.pumpWidget(_wrap(FakeNotificationRepository.withUnread()));
    await tester.pumpAndSettle();
    expect(find.text('Expert replied'), findsOneWidget);
    expect(find.text('Your crop report has received a reply.'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('F05 error shows retry and retry loads again', (tester) async {
    final repo = FakeNotificationRepository.failing(
      const AppFailure.unavailable(),
    );
    await tester.pumpWidget(_wrap(repo));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    final callsBeforeRetry = repo.listCalls;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repo.listCalls, callsBeforeRetry + 1);
  });

  testWidgets('F05 opens the linked case after a tap', (tester) async {
    await tester.pumpWidget(_wrap(FakeNotificationRepository.withUnread()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your crop report has received a reply.'));
    await tester.pumpAndSettle();
    expect(
      find.text('case:00000000-0000-4000-8000-000000000021'),
      findsOneWidget,
    );
  });
}
