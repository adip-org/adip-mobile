import 'dart:async';
import 'dart:typed_data';

import 'package:adip_mobile/core/config/app_config.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/expert_review/data/models/referral.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/fake_referral_repository.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/referral_repository.dart';
import 'package:adip_mobile/features/expert_review/presentation/providers/referral_queue_provider.dart';
import 'package:adip_mobile/features/notifications/data/models/notification_models.dart';
import 'package:adip_mobile/features/notifications/data/repositories/notification_repository.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/inbox_provider.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/notification_providers.dart';
import 'package:adip_mobile/features/notifications/presentation/providers/unread_badge_provider.dart';
import 'package:adip_mobile/features/report_management/data/models/report_models.dart';
import 'package:adip_mobile/features/report_management/data/repositories/report_repository.dart';
import 'package:adip_mobile/features/report_management/presentation/providers/report_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';

class _Session extends SessionController {
  _Session(this.initial);
  final AuthUser initial;
  @override
  SessionState build() => Authenticated(initial);
  void change(SessionState value) => state = value;
}

class _Cases extends Fake implements CropRepository {
  final requests = <Completer<CasePage>>[];
  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) {
    final request = Completer<CasePage>();
    requests.add(request);
    return request.future;
  }
}

class _Queue extends Fake implements ReferralRepository {
  int reads = 0;
  @override
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20}) async =>
      ReferralPage(
        items: reads++ == 0 ? [FakeReferralRepository.referralA] : [],
        nextCursor: null,
      );
}

class _Notifications extends Fake implements NotificationRepository {
  final requests = <Completer<NotificationPage>>[];
  @override
  Future<NotificationPage> list({String? cursor, int limit = 20}) {
    final c = Completer<NotificationPage>();
    requests.add(c);
    return c.future;
  }
}

class _Reports extends Fake implements ReportRepository {
  int summaryReads = 0;
  int listReads = 0;
  @override
  Future<ReportSummary> getSummary(ReportFilter filter) async => ReportSummary(
    pending: summaryReads++ == 0 ? 3 : 0,
    answered: 1,
    averageReplySeconds: 60,
  );
  @override
  Future<ReportRowPage> listCases(
    ReportFilter filter, {
    String? cursor,
    int limit = 50,
  }) async => ReportRowPage(
    items: listReads++ == 0
        ? [
            ReportRow(
              caseId: 'case-a',
              cropName: 'Maize',
              status: 'referred',
              createdAt: DateTime.utc(2026),
              replySeconds: null,
            ),
          ]
        : const [],
    nextCursor: null,
  );
  @override
  Future<ReportExportFile> exportExcel(ReportFilter filter) async =>
      ReportExportFile(
        bytes: Uint8List.fromList([1, 2, 3]),
        filename: 'report.xlsx',
      );
}

class _Sharer extends Fake implements ReportFileSharer {
  int clears = 0;
  @override
  Future<void> clearCachedReports() async => clears++;
}

void main() {
  test(
    'farmer switch clears cases and discards an old in-flight refresh',
    () async {
      final repo = _Cases();
      final session = _Session(farmerA);
      final c = ProviderContainer.test(
        overrides: [
          sessionProvider.overrideWith(() => session),
          cropRepositoryProvider.overrideWithValue(repo),
        ],
      );
      c.listen(farmerCasesProvider, (_, _) {});
      final page = CasePage(
        items: [
          CropCase(
            id: 'old',
            cropName: 'Maize',
            symptoms: 'Spots',
            status: CaseStatus.submitted,
            referralPending: false,
            createdAt: DateTime.utc(2026),
          ),
        ],
        nextCursor: null,
      );
      repo.requests.single.complete(page);
      expect(await c.read(farmerCasesProvider.future), hasLength(1));
      final refresh = c.read(farmerCasesProvider.notifier).refresh();
      await c.pump();
      final late = repo.requests.last;
      session.change(const SignedOut());
      expect(await c.read(farmerCasesProvider.future), isEmpty);
      session.change(
        const Authenticated(
          AuthUser(id: 'farmer-b', role: UserRole.farmer, woredaIds: []),
        ),
      );
      c.read(farmerCasesProvider);
      repo.requests.last.complete(const CasePage(items: [], nextCursor: null));
      late.complete(page);
      await refresh;
      expect(await c.read(farmerCasesProvider.future), isEmpty);
    },
  );

  test(
    'expert switch drops the previous queue and loads the new worker',
    () async {
      final repo = _Queue();
      final session = _Session(expertA);
      final c = ProviderContainer.test(
        overrides: [
          sessionProvider.overrideWith(() => session),
          referralRepositoryProvider.overrideWithValue(repo),
        ],
      );
      c.listen(referralQueueProvider, (_, _) {});
      expect(
        (await c.read(referralQueueProvider.future)).page!.items,
        hasLength(1),
      );
      session.change(const SignedOut());
      expect((await c.read(referralQueueProvider.future)).page!.items, isEmpty);
      session.change(
        const Authenticated(
          AuthUser(
            id: 'expert-b',
            role: UserRole.extensionWorker,
            woredaIds: [],
          ),
        ),
      );
      expect((await c.read(referralQueueProvider.future)).page!.items, isEmpty);
      expect(repo.reads, 2);
    },
  );

  test(
    'cropRepositoryProvider recreates on logout so photo cache cannot leak',
    () async {
      final session = _Session(farmerA);
      final c = ProviderContainer.test(
        overrides: [
          sessionProvider.overrideWith(() => session),
          appConfigProvider.overrideWithValue(testConfig),
        ],
      );
      final repoA = c.read(cropRepositoryProvider);
      session.change(const SignedOut());
      final repoSignedOut = c.read(cropRepositoryProvider);
      expect(identical(repoA, repoSignedOut), isFalse);
      session.change(
        const Authenticated(
          AuthUser(id: 'farmer-b', role: UserRole.farmer, woredaIds: []),
        ),
      );
      final repoB = c.read(cropRepositoryProvider);
      expect(identical(repoSignedOut, repoB), isFalse);
    },
  );

  test('casePhotoProvider uses FakeCropRepository in mock mode', () async {
    final session = _Session(expertA);
    final c = ProviderContainer.test(
      overrides: [
        sessionProvider.overrideWith(() => session),
        appConfigProvider.overrideWithValue(
          const AppConfig(
            appEnv: 'test',
            useMocks: true,
            authBaseUrl: 'http://auth.test/v1',
            cropBaseUrl: 'http://crop.test/v1',
            reviewBaseUrl: 'http://review.test/v1',
            notificationBaseUrl: 'http://notifications.test/v1',
            reportBaseUrl: 'http://reports.test/v1',
          ),
        ),
      ],
    );
    final bytes = await c.read(
      casePhotoProvider((caseId: 'c1', photoId: 'p1')).future,
    );
    expect(bytes, isNotNull);
    expect(bytes, isNotEmpty);
  });

  test(
    'notifications clear on logout and ignore late loads from prior session',
    () async {
      final repo = _Notifications();
      final session = _Session(farmerA);
      final c = ProviderContainer.test(
        overrides: [
          sessionProvider.overrideWith(() => session),
          notificationRepositoryProvider.overrideWithValue(repo),
        ],
      );
      c.listen(inboxProvider, (_, _) {});
      c.listen(unreadBadgeProvider, (_, _) {});
      await c.pump();
      final oldInboxReq = repo.requests.first;
      oldInboxReq.complete(
        NotificationPage(
          items: [
            FarmerNotification(
              id: 'n1',
              caseId: 'c1',
              message: 'Private reply',
              readAt: null,
              createdAt: DateTime.utc(2026),
            ),
          ],
          nextCursor: null,
          unreadCount: 1,
        ),
      );
      expect((await c.read(inboxProvider.future)).items, hasLength(1));

      session.change(const SignedOut());
      expect((await c.read(inboxProvider.future)).items, isEmpty);
      expect(c.read(unreadBadgeProvider), 0);

      for (final req in repo.requests) {
        if (!req.isCompleted) {
          req.complete(
            const NotificationPage(items: [], nextCursor: null, unreadCount: 9),
          );
        }
      }
      await c.pump();
      expect(c.read(unreadBadgeProvider), 0);
    },
  );

  test(
    'reports summary, dashboard, filter cache, and export clear on logout',
    () async {
      final repo = _Reports();
      final sharer = _Sharer();
      final session = _Session(expertA);
      final c = ProviderContainer.test(
        overrides: [
          sessionProvider.overrideWith(() => session),
          appConfigProvider.overrideWithValue(testConfig),
          clockProvider.overrideWithValue(() => fixedNow),
          reportRepositoryProvider.overrideWithValue(repo),
          reportFileSharerProvider.overrideWithValue(sharer),
        ],
      );
      c.listen(reportFilterProvider, (_, _) {});
      c.listen(expertHomeSummaryProvider, (_, _) {});
      c.listen(reportDashboardProvider, (_, _) {});
      c.listen(reportExportProvider, (_, _) {});

      expect((await c.read(expertHomeSummaryProvider.future)).pending, 3);
      expect((await c.read(reportDashboardProvider.future)).rows, hasLength(1));
      await c
          .read(reportExportProvider.notifier)
          .downloadExport(c.read(reportFilterProvider));
      expect(c.read(reportExportProvider).lastFile, isNotNull);

      session.change(const SignedOut());
      await c.pump();
      expect(sharer.clears, 1);
      expect(c.read(reportExportProvider).lastFile, isNull);
      expect((await c.read(expertHomeSummaryProvider.future)).pending, 0);
      expect((await c.read(reportDashboardProvider.future)).rows, isEmpty);

      session.change(
        const Authenticated(
          AuthUser(
            id: 'expert-b',
            role: UserRole.extensionWorker,
            woredaIds: [],
          ),
        ),
      );
      expect((await c.read(expertHomeSummaryProvider.future)).pending, 0);
      expect((await c.read(reportDashboardProvider.future)).rows, isEmpty);
    },
  );
}
