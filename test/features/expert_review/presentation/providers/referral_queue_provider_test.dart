import 'dart:async';

import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/expert_review/data/models/referral.dart';
import 'package:adip_mobile/features/expert_review/data/repositories/referral_repository.dart';
import 'package:adip_mobile/features/expert_review/presentation/providers/referral_queue_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';

ReferralSummary _referral(String id) => ReferralSummary(
  id: id,
  caseId: 'case-$id',
  woredaId: '00000000-0000-4000-8000-000000000011',
  createdAt: DateTime.utc(2026, 12, 13),
  cropName: 'Maize',
  symptoms: 'Spots',
  status: ReferralCaseStatus.referred,
  photoId: null,
);

/// Serves page 1 for a null cursor and [page2] for cursor '20', so a
/// refresh (which asks for page 1 again) behaves like the real API.
class _ScriptedReferralRepository extends Fake
    implements ReferralRepository {
  _ScriptedReferralRepository(this.page2);

  final Future<ReferralPage> Function() page2;
  final cursors = <String?>[];

  @override
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20}) {
    cursors.add(cursor);
    if (cursor == null) {
      return Future.value(
        ReferralPage(
          items: [_referral('ref-1'), _referral('ref-2')],
          nextCursor: '20',
        ),
      );
    }
    return page2();
  }
}

ProviderContainer _container(_ScriptedReferralRepository repo) {
  final container = ProviderContainer.test(
    overrides: [
      activeUserProvider.overrideWithValue(expertA),
      referralRepositoryProvider.overrideWithValue(repo),
    ],
  );
  container.listen(referralQueueProvider, (_, _) {});
  return container;
}

List<String> _ids(ProviderContainer container) => [
  for (final item
      in container.read(referralQueueProvider).asData!.value.page!.items)
    item.id,
];

void main() {
  group('ReferralQueueController.loadMore', () {
    test('appends page 2 in order and clears nextCursor', () async {
      final repo = _ScriptedReferralRepository(
        () async => ReferralPage(
          items: [_referral('ref-3'), _referral('ref-4')],
          nextCursor: null,
        ),
      );
      final container = _container(repo);

      final first = await container.read(referralQueueProvider.future);
      expect(first.page!.items.map((r) => r.id), ['ref-1', 'ref-2']);
      expect(first.page!.nextCursor, '20');

      await container.read(referralQueueProvider.notifier).loadMore();

      expect(repo.cursors, [null, '20']);
      expect(_ids(container), ['ref-1', 'ref-2', 'ref-3', 'ref-4']);
      expect(
        container.read(referralQueueProvider).asData!.value.page!.nextCursor,
        isNull,
      );
    });

    test('a duplicate id on page 2 appears once', () async {
      final repo = _ScriptedReferralRepository(
        () async => ReferralPage(
          items: [_referral('ref-2'), _referral('ref-3')],
          nextCursor: null,
        ),
      );
      final container = _container(repo);
      await container.read(referralQueueProvider.future);

      await container.read(referralQueueProvider.notifier).loadMore();

      expect(_ids(container), ['ref-1', 'ref-2', 'ref-3']);
    });

    test(
      'a throwing page 2 keeps page 1, keeps nextCursor and rethrows',
      () async {
        final repo = _ScriptedReferralRepository(
          () async => throw const AppFailure(FailureKind.unavailable),
        );
        final container = _container(repo);
        await container.read(referralQueueProvider.future);

        await expectLater(
          container.read(referralQueueProvider.notifier).loadMore(),
          throwsA(isA<AppFailure>()),
        );

        expect(_ids(container), ['ref-1', 'ref-2']);
        expect(
          container.read(referralQueueProvider).asData!.value.page!.nextCursor,
          '20',
        );
      },
    );

    test('refresh while page 2 is pending drops the late page', () async {
      final pending = Completer<ReferralPage>();
      final repo = _ScriptedReferralRepository(() => pending.future);
      final container = _container(repo);
      await container.read(referralQueueProvider.future);

      final loadMore = container
          .read(referralQueueProvider.notifier)
          .loadMore();
      expect(repo.cursors, [null, '20']);

      await container.read(referralQueueProvider.notifier).refresh();
      pending.complete(
        ReferralPage(items: [_referral('ref-3')], nextCursor: null),
      );
      await loadMore;

      expect(_ids(container), ['ref-1', 'ref-2']);
      expect(
        container.read(referralQueueProvider).asData!.value.page!.nextCursor,
        '20',
      );
    });
  });
}
