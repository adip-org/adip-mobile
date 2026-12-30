import 'dart:async';

import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';

CropCase _case(String id) => CropCase(
  id: id,
  cropName: 'Maize',
  symptoms: 'Spots',
  status: CaseStatus.submitted,
  referralPending: false,
  createdAt: DateTime.utc(2026, 12, 13),
);

/// Serves page 1 for a null cursor and [page2] for cursor '20', so a
/// refresh (which asks for page 1 again) behaves like the real API.
class _ScriptedCropRepository extends Fake implements CropRepository {
  _ScriptedCropRepository(this.page2);

  final Future<CasePage> Function() page2;
  final cursors = <String?>[];

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) {
    cursors.add(cursor);
    if (cursor == null) {
      return Future.value(
        CasePage(items: [_case('case-1'), _case('case-2')], nextCursor: '20'),
      );
    }
    return page2();
  }
}

ProviderContainer _container(_ScriptedCropRepository repo) {
  final container = ProviderContainer.test(
    overrides: [
      activeUserProvider.overrideWithValue(farmerA),
      cropRepositoryProvider.overrideWithValue(repo),
    ],
  );
  container.listen(farmerCasesProvider, (_, _) {});
  return container;
}

List<String> _ids(ProviderContainer container) => [
  for (final cropCase in container.read(farmerCasesProvider).asData!.value)
    cropCase.id,
];

void main() {
  group('FarmerCasesController.loadMore', () {
    test('appends page 2 in order and clears hasMore', () async {
      final repo = _ScriptedCropRepository(
        () async => CasePage(
          items: [_case('case-3'), _case('case-4')],
          nextCursor: null,
        ),
      );
      final container = _container(repo);

      expect(
        (await container.read(farmerCasesProvider.future)).map((c) => c.id),
        ['case-1', 'case-2'],
      );
      expect(container.read(farmerCasesProvider.notifier).hasMore, isTrue);

      await container.read(farmerCasesProvider.notifier).loadMore();

      expect(repo.cursors, [null, '20']);
      expect(_ids(container), ['case-1', 'case-2', 'case-3', 'case-4']);
      expect(container.read(farmerCasesProvider.notifier).hasMore, isFalse);
    });

    test('a duplicate id on page 2 appears once', () async {
      final repo = _ScriptedCropRepository(
        () async => CasePage(
          items: [_case('case-2'), _case('case-3')],
          nextCursor: null,
        ),
      );
      final container = _container(repo);
      await container.read(farmerCasesProvider.future);

      await container.read(farmerCasesProvider.notifier).loadMore();

      expect(_ids(container), ['case-1', 'case-2', 'case-3']);
    });

    test(
      'a throwing page 2 keeps page 1, keeps hasMore and rethrows',
      () async {
        final repo = _ScriptedCropRepository(
          () async => throw const AppFailure(FailureKind.unavailable),
        );
        final container = _container(repo);
        await container.read(farmerCasesProvider.future);

        await expectLater(
          container.read(farmerCasesProvider.notifier).loadMore(),
          throwsA(isA<AppFailure>()),
        );

        expect(_ids(container), ['case-1', 'case-2']);
        expect(container.read(farmerCasesProvider.notifier).hasMore, isTrue);
      },
    );

    test('refresh while page 2 is pending drops the late page', () async {
      final pending = Completer<CasePage>();
      final repo = _ScriptedCropRepository(() => pending.future);
      final container = _container(repo);
      await container.read(farmerCasesProvider.future);

      final loadMore = container
          .read(farmerCasesProvider.notifier)
          .loadMore();
      expect(repo.cursors, [null, '20']);

      await container.read(farmerCasesProvider.notifier).refresh();
      pending.complete(
        CasePage(items: [_case('case-3')], nextCursor: null),
      );
      await loadMore;

      expect(_ids(container), ['case-1', 'case-2']);
      expect(container.read(farmerCasesProvider.notifier).hasMore, isTrue);
    });
  });
}
