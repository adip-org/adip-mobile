import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/expert_review/data/models/referral.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/referral_repository.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/widgets/case_photo_image.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import '../../../../helpers/fake_auth.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/fake_referral_repository.dart';
import 'package:adip_mobile/features/expert_review/presentation/providers/referral_queue_provider.dart';
import 'package:adip_mobile/features/expert_review/presentation/screens/referral_reply_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const referralId = '00000000-0000-4000-8000-000000000031';

  Future<void> pumpReply(WidgetTester tester, ReferralRepository repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeUserProvider.overrideWithValue(expertA),
          referralRepositoryProvider.overrideWithValue(repo),
          casePhotoProvider.overrideWith(
            (ref, _) async => Uint8List.fromList(
              base64Decode(
                'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgS8AAAAASUVORK5CYII=',
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReferralReplyScreen(referralId: referralId),
        ),
      ),
    );
  }

  testWidgets('E03 offers advice or a clearer photo and sends once', (
    tester,
  ) async {
    final repo = FakeReferralRepository.withReferrals();
    await pumpReply(tester, repo);
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReferralReplyScreen)),
    );
    final sub = container.listen(referralQueueProvider, (_, _) {});
    addTearDown(sub.close);
    await tester.pumpAndSettle();
    expect(repo.listCalls, 1);
    expect(find.byType(CasePhotoImage), findsOneWidget);
    expect(find.text('Preliminary AI feedback'), findsOneWidget);
    expect(find.text('Confidence: 42%'), findsOneWidget);
    expect(find.text('Leaf discoloration'), findsOneWidget);
    expect(find.text('Advice'), findsOneWidget);
    expect(find.text('Request a clearer photo'), findsOneWidget);
    expect(find.text('Leaf spots'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(ReferralReplyScreen.submitKey),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(ReferralReplyScreen.submitKey));
    await tester.pump();
    expect(find.text('Write a message before you send.'), findsOneWidget);
    expect(repo.replyCalls, 0);

    await tester.enterText(
      find.byKey(ReferralReplyScreen.messageKey),
      'Check the lower leaves.',
    );
    await tester.ensureVisible(find.byKey(ReferralReplyScreen.submitKey));
    await tester.tap(find.byKey(ReferralReplyScreen.submitKey));
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.byKey(ReferralReplyScreen.submitKey))
          .onPressed,
      isNull,
    );
    await tester.pumpAndSettle();

    expect(repo.listCalls, 2);
    expect(repo.replyCalls, 1);
    expect(find.text('Reply sent'), findsOneWidget);
    expect(find.byKey(ReferralReplyScreen.submitKey), findsNothing);
  });
  testWidgets(
    'reopening an answered referral shows saved advice without a form',
    (tester) async {
      final repo = FakeReferralRepository.withReferrals();
      await tester.runAsync(
        () => repo.sendReply(
          referralId,
          action: ReviewReplyAction.advise,
          message: 'Stored advice',
          idempotencyKey: 'saved',
        ),
      );
      await pumpReply(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text('Stored advice'), findsOneWidget);
      expect(find.byKey(ReferralReplyScreen.submitKey), findsNothing);
    },
  );

  testWidgets(
    'E03 localizes unknown referral reasons and surfaces send errors',
    (tester) async {
      final repo = _FailingSendRepo(
        item: ReferralSummary(
          id: referralId,
          caseId: '00000000-0000-4000-8000-000000000022',
          woredaId: '00000000-0000-4000-8000-000000000011',
          createdAt: DateTime.utc(2026, 12, 13, 9),
          cropName: 'Teff',
          symptoms: 'Rust spots',
          status: ReferralCaseStatus.referred,
          photoId: null,
          reason: 'some_future_reason',
        ),
        failure: const AppFailure.unavailable(),
      );
      await pumpReply(tester, repo);
      await tester.pumpAndSettle();

      expect(find.text('some_future_reason'), findsNothing);
      expect(find.text('Referred for expert review.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(ReferralReplyScreen.messageKey),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(ReferralReplyScreen.messageKey),
        'Try again later.',
      );
      await tester.scrollUntilVisible(
        find.byKey(ReferralReplyScreen.submitKey),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(ReferralReplyScreen.submitKey));
      await tester.pumpAndSettle();

      expect(
        find.text("Couldn't send your reply. Please try again."),
        findsOneWidget,
      );
      expect(repo.getCalls, greaterThanOrEqualTo(2));
    },
  );

  test('FakeReferralRepository tracks replies per referral ID', () async {
    final repo = FakeReferralRepository.withReferrals();
    final first = await repo.sendReply(
      referralId,
      action: ReviewReplyAction.advise,
      message: 'First reply',
      idempotencyKey: 'k1',
    );
    expect(first.caseId, FakeReferralRepository.referralA.caseId);
    await expectLater(
      repo.sendReply(
        '00000000-0000-4000-8000-000000000099',
        action: ReviewReplyAction.advise,
        message: 'Unknown',
        idempotencyKey: 'k2',
      ),
      throwsA(
        isA<AppFailure>().having((e) => e.kind, 'kind', FailureKind.notFound),
      ),
    );
  });
}

class _FailingSendRepo implements ReferralRepository {
  _FailingSendRepo({required this.item, required this.failure});
  final ReferralSummary item;
  final AppFailure failure;
  int getCalls = 0;

  @override
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20}) async =>
      ReferralPage(items: [item], nextCursor: null);

  @override
  Future<ReferralSummary> getReferral(String referralId) async {
    getCalls++;
    return item;
  }

  @override
  Future<WorkerReply> sendReply(
    String referralId, {
    required ReviewReplyAction action,
    required String message,
    required String idempotencyKey,
  }) async {
    throw failure;
  }
}
