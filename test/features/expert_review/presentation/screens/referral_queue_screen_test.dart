import 'dart:convert';
import 'dart:typed_data';

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/fake_referral_repository.dart';
import 'package:adip_mobile/features/expert_review/presentation/providers/referral_queue_provider.dart';
import 'package:adip_mobile/features/expert_review/presentation/screens/referral_queue_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  final pixelBytes = Uint8List.fromList(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgS8AAAAASUVORK5CYII=',
    ),
  );

  Future<void> pumpQueue(
    WidgetTester tester,
    FakeReferralRepository repo,
  ) async {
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
          home: const ReferralQueueScreen(),
        ),
      ),
    );
  }

  testWidgets('E02 shows the empty pending queue with Refresh action', (
    tester,
  ) async {
    final repo = FakeReferralRepository.empty();
    await pumpQueue(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text('Review cases'), findsOneWidget);
    expect(find.text('Adaa'), findsOneWidget);
    expect(find.text('No cases waiting for review.'), findsOneWidget);
    expect(
      find.text('New referrals from your woreda will show here.'),
      findsOneWidget,
    );
    expect(repo.listCalls, 1);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Refresh'));
    await tester.pumpAndSettle();
    expect(repo.listCalls, 2);
  });

  testWidgets('E02 shows referral card and switches Pending / Answered tabs', (
    tester,
  ) async {
    await pumpQueue(tester, FakeReferralRepository.withReferrals());
    await tester.pumpAndSettle();

    expect(find.text('Maize, FW-000000'), findsOneWidget);
    expect(find.text('Pending review'), findsOneWidget);
    expect(find.text('AI uncertain'), findsOneWidget);

    await tester.tap(find.text('Answered'));
    await tester.pumpAndSettle();
    expect(find.text('No answered cases yet'), findsOneWidget);

    await tester.tap(find.text('Pending'));
    await tester.pumpAndSettle();
    expect(find.text('Maize, FW-000000'), findsOneWidget);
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
