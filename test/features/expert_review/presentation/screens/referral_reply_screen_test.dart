import 'dart:convert';
import 'dart:typed_data';

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/widgets/case_photo_image.dart';
import 'package:adip_mobile/features/expert_review/data/models/referral.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/fake_referral_repository.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/referral_repository.dart';
import 'package:adip_mobile/features/expert_review/presentation/providers/referral_queue_provider.dart';
import 'package:adip_mobile/features/expert_review/presentation/screens/referral_reply_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  const referralId = '00000000-0000-4000-8000-000000000031';
  final pixelBytes = Uint8List.fromList(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgS8AAAAASUVORK5CYII=',
    ),
  );

  Future<void> pumpReply(WidgetTester tester, ReferralRepository repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeUserProvider.overrideWithValue(expertA),
          referralRepositoryProvider.overrideWithValue(repo),
          assignedLocationsProvider.overrideWithValue(
            const AsyncData([
              AssignedLocation(
                woredaId: '00000000-0000-4000-8000-000000000011',
                woredaName: 'Adaa',
              ),
            ]),
          ),
          casePhotoProvider.overrideWith((ref, _) async => pixelBytes),
        ],
        child: MaterialApp(
          theme: FwTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ReferralReplyScreen(referralId: referralId),
        ),
      ),
    );
  }

  testWidgets('E03 renders cards, selects response type, and shows E03-sent', (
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
    expect(find.text('Maize FW-000000'), findsOneWidget);
    expect(find.text('Preliminary AI outcome'), findsOneWidget);
    expect(find.text('Leaf discoloration'), findsOneWidget);
    expect(find.text('Confidence: 42%'), findsOneWidget);
    expect(
      find.text('Referral reason: AI uncertain. Farmer said: Leaf spots'),
      findsOneWidget,
    );
    expect(find.text('Reply to farmer'), findsOneWidget);
    expect(find.text('Response type'), findsOneWidget);
    expect(find.text('Advice'), findsOneWidget);

    // Switch response type via selector sheet and back to Advice
    await tester.tap(find.byKey(ReferralReplyScreen.responseTypeKey));
    await tester.pumpAndSettle();
    expect(find.text('Request a clearer photo'), findsOneWidget);
    await tester.tap(find.text('Request a clearer photo'));
    await tester.pumpAndSettle();
    expect(find.text('Request a clearer photo'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ReferralReplyScreen.submitKey));
    await tester.pump();
    expect(find.text('Write a message before you send.'), findsOneWidget);
    expect(repo.replyCalls, 0);

    await tester.enterText(
      find.byKey(ReferralReplyScreen.messageKey),
      'Check the lower leaves.',
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ReferralReplyScreen.submitKey));
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.byKey(ReferralReplyScreen.submitKey))
          .onPressed,
      isNull,
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(repo.listCalls, 2);
    expect(repo.replyCalls, 1);
    // E03-sent confirmation screen
    expect(find.text('Reply sent.'), findsOneWidget);
    expect(find.text('The farmer will see it in the app.'), findsOneWidget);
    expect(find.text('Your reply'), findsOneWidget);
    expect(find.text('Check the lower leaves.'), findsOneWidget);
    expect(find.text('Back to queue'), findsOneWidget);
    expect(find.text('View dashboard'), findsOneWidget);
    expect(find.byKey(ReferralReplyScreen.submitKey), findsNothing);
  });

  testWidgets('reopening an answered referral shows saved advice card', (
    tester,
  ) async {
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
    expect(find.text('Your reply'), findsOneWidget);
    expect(find.text('Stored advice'), findsOneWidget);
    expect(find.byKey(ReferralReplyScreen.submitKey), findsNothing);
  });

  testWidgets('E03 localizes unknown referral reasons and surfaces send errors', (
    tester,
  ) async {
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
    expect(
      find.text(
        'Referral reason: Referred for expert review.. Farmer said: Rust spots',
      ),
      findsOneWidget,
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ReferralReplyScreen.messageKey),
      'Try again later.',
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ReferralReplyScreen.submitKey));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't send your reply. Please try again."),
      findsOneWidget,
    );
    expect(repo.getCalls, greaterThanOrEqualTo(2));
  });

  test('FakeReferralRepository tracks replies per referral ID', () async {
    final repo = FakeReferralRepository.withReferrals();
    final first = await repo.sendReply(
      referralId,
      action: ReviewReplyAction.advise,
      message: 'First reply',
      idempotencyKey: 'k1',
    );
    expect(first.caseId, FakeReferralRepository.referralA.caseId);
    expect(first.correctionVerdict, isNull);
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
  test('FakeReferralRepository stores the E03 correction (CR-009)', () async {
    final repo = FakeReferralRepository.withReferrals();
    final reply = await repo.sendReply(
      referralId,
      action: ReviewReplyAction.advise,
      message: 'It is streak virus, not leaf blight.',
      idempotencyKey: 'k-correction',
      correctionVerdict: CorrectionVerdict.incorrect,
      correctedLabel: 'Maize streak virus',
      correctionNote: 'Internal only.',
    );
    expect(reply.correctionVerdict, CorrectionVerdict.incorrect);
    expect(reply.correctedLabel, 'Maize streak virus');
    final saved = await repo.getReferral(referralId);
    expect(saved.workerReply?.correctedLabel, 'Maize streak virus');
    expect(
      saved.workerReply?.correctionVerdict,
      CorrectionVerdict.incorrect,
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
    CorrectionVerdict? correctionVerdict,
    String? correctedLabel,
    String? correctionNote,
  }) async {
    throw failure;
  }
}
