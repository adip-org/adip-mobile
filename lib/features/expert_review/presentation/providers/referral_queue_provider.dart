import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/app_failure.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../../core/network/dio_factory.dart';
import '../../data/models/referral.dart';
import '../../data/repositories/fake_referral_repository.dart';
import '../../data/repositories/http_referral_repository.dart';
import '../../data/repositories/referral_repository.dart';

final referralRepositoryProvider = Provider<ReferralRepository>((ref) {
  ref.watch(activeUserProvider);
  final config = ref.watch(appConfigProvider);
  if (config.useMocks) return FakeReferralRepository.withReferrals();
  return HttpReferralRepository(ref.watch(reviewDioProvider));
});

/// Queue result. A failure stays in the value so retry does not surface
/// an uncaught provider error.
class ReferralQueueView {
  const ReferralQueueView({this.page, this.failure});

  final ReferralPage? page;
  final AppFailure? failure;
}

final referralQueueProvider =
    AsyncNotifierProvider<ReferralQueueController, ReferralQueueView>(
      ReferralQueueController.new,
    );

class ReferralQueueController extends AsyncNotifier<ReferralQueueView> {
  static const pageSize = 20;
  int _generation = 0;

  @override
  Future<ReferralQueueView> build() async {
    _generation++;
    if (ref.watch(activeUserProvider)?.role != UserRole.extensionWorker) {
      return const ReferralQueueView(
        page: ReferralPage(items: [], nextCursor: null),
      );
    }
    try {
      final page = await ref
          .watch(referralRepositoryProvider)
          .listReferrals(limit: pageSize);
      return ReferralQueueView(page: page);
    } on AppFailure catch (failure) {
      return ReferralQueueView(failure: failure);
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Appends the next page of the queue. Throws on failure and keeps what is
  /// loaded. A refresh while loading drops the late page.
  Future<void> loadMore() async {
    final page = state.asData?.value.page;
    final cursor = page?.nextCursor;
    if (page == null || cursor == null || cursor.isEmpty) return;
    final generation = _generation;
    final next = await ref
        .read(referralRepositoryProvider)
        .listReferrals(cursor: cursor, limit: pageSize);
    if (generation != _generation) return;
    final seen = {for (final r in page.items) r.id};
    state = AsyncData(
      ReferralQueueView(
        page: ReferralPage(
          items: [
            ...page.items,
            for (final r in next.items)
              if (!seen.contains(r.id)) r,
          ],
          nextCursor: next.nextCursor,
        ),
      ),
    );
  }
}
