import 'dart:typed_data';

import 'package:adip_mobile/app/router.dart';
import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/widgets/fw_farmer_bottom_nav.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/farmer_dashboard/presentation/screens/farmer_home_screen.dart';
import 'package:adip_mobile/features/notifications/data/repositories/fake_notification_repository.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/inbox_provider.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/notification_providers.dart';
import 'package:adip_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth.dart';

class _EmptyCropRepository implements CropRepository {
  @override
  Future<LookupPage> listAdminAreas({String? cursor, int limit = 20}) async =>
      const LookupPage(items: []);

  @override
  Future<List<AssignedLocation>> listAssignedLocations() async => const [];

  @override
  Future<LookupPage> listCrops({String? cursor, int limit = 20}) async =>
      const LookupPage(items: []);

  @override
  Future<CropCase> createCase(CaseInput input, {String? idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<CropCase> updateCase(String caseId, CaseInput input) =>
      throw UnimplementedError();

  @override
  Future<CropCase> updateSymptoms(String caseId, String symptoms) =>
      throw UnimplementedError();

  @override
  Future<void> deleteCase(String caseId) => throw UnimplementedError();

  @override
  Future<CropCase> uploadPhoto(
    String caseId,
    PhotoSelection photo,
    String idempotencyKey,
  ) => throw UnimplementedError();

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) async =>
      const CasePage(items: []);

  @override
  Future<CropCase> getCase(String caseId) => throw UnimplementedError();

  @override
  Future<CropCase> referCase(String caseId, String idempotencyKey) =>
      throw UnimplementedError();

  @override
  Future<Uint8List> fetchPhotoBytes(String caseId, String photoId) =>
      throw UnimplementedError();
}

void main() {
  testWidgets(
    'unread badge appears and clears after the inbox is marked read',
    (tester) async {
      final notifications = FakeNotificationRepository.withUnread();
      final tokens = MemoryTokenStorage();
      await tokens.save(
        token: 'farmer-token',
        expiresAt: DateTime.utc(2026, 12, 14),
      );
      final router = GoRouter(
        initialLocation: Routes.farmerHome,
        routes: [
          GoRoute(
            path: Routes.farmerHome,
            builder: (_, _) => const FarmerHomeScreen(),
          ),
          GoRoute(
            path: Routes.notifications,
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: Routes.caseDetail,
            builder: (_, state) => Text('case:${state.pathParameters['id']}'),
          ),
          GoRoute(path: Routes.cases, builder: (_, _) => const Text('cases')),
          GoRoute(path: Routes.newCase, builder: (_, _) => const Text('new')),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...authOverrides(ScriptedAuthRepository(), tokens),
            cropRepositoryProvider.overrideWithValue(_EmptyCropRepository()),
            notificationRepositoryProvider.overrideWithValue(notifications),
          ],
          child: MaterialApp.router(
            theme: FwTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(FwFarmerBottomNav.unreadDotKey), findsOneWidget);

      await tester.tap(find.text('Alerts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Your crop report has received a reply.'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.text('case:00000000-0000-4000-8000-000000000021')),
      );
      expect(container.read(inboxProvider).asData?.value.unreadCount, 0);

      router.go(Routes.farmerHome);
      await tester.pumpAndSettle();
      expect(find.byKey(FwFarmerBottomNav.unreadDotKey), findsNothing);
    },
  );
}
