import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import '../../../../helpers/fake_auth.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/fake_referral_repository.dart';
import 'package:adip_mobile/features/expert_review/presentation/providers/referral_queue_provider.dart';
import 'package:adip_mobile/features/expert_review/presentation/screens/referral_queue_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpQueue(
    WidgetTester tester,
    FakeReferralRepository repo,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeUserProvider.overrideWithValue(expertA),
          referralRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReferralQueueScreen(),
        ),
      ),
    );
  }

  testWidgets('E02 shows the empty queue', (tester) async {
    await pumpQueue(tester, FakeReferralRepository.empty());
    await tester.pumpAndSettle();
    expect(find.text('No referrals yet'), findsOneWidget);
    expect(
      find.text('Cases from your woreda will show up here.'),
      findsOneWidget,
    );
  });

  testWidgets('E02 shows a loaded referral', (tester) async {
    await pumpQueue(tester, FakeReferralRepository.withReferrals());
    await tester.pumpAndSettle();
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
  });

  testWidgets('E02 retry asks the repository again', (tester) async {
    final repo = FakeReferralRepository.failing(const AppFailure.unavailable());
    await pumpQueue(tester, repo);
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load your referrals."), findsOneWidget);
    expect(repo.listCalls, 1);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(repo.listCalls, 2);
  });
}
