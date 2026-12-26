import 'package:adip_mobile/features/expert_review/data/repositories/fake_referral_repository.dart';
import 'package:adip_mobile/features/expert_review/presentation/providers/referral_queue_provider.dart';
import 'package:adip_mobile/features/expert_review/presentation/screens/referral_reply_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const referralId = '00000000-0000-4000-8000-000000000031';

  Future<void> pumpReply(
    WidgetTester tester,
    FakeReferralRepository repo,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [referralRepositoryProvider.overrideWithValue(repo)],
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

    expect(find.text('Advice'), findsOneWidget);
    expect(find.text('Request a clearer photo'), findsOneWidget);
    expect(find.text('Leaf spots'), findsOneWidget);

    await tester.tap(find.byKey(ReferralReplyScreen.submitKey));
    await tester.pump();
    expect(find.text('Write a message before you send.'), findsOneWidget);
    expect(repo.replyCalls, 0);

    await tester.enterText(
      find.byKey(ReferralReplyScreen.messageKey),
      'Check the lower leaves.',
    );
    await tester.tap(find.byKey(ReferralReplyScreen.submitKey));
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.byKey(ReferralReplyScreen.submitKey))
          .onPressed,
      isNull,
    );
    await tester.pumpAndSettle();

    expect(repo.replyCalls, 1);
    expect(find.text('Reply sent'), findsOneWidget);
    expect(find.byKey(ReferralReplyScreen.submitKey), findsNothing);
  });
}
