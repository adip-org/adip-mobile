import '../../../../core/network/app_failure.dart';
import '../models/referral.dart';
import 'referral_repository.dart';

/// Fixture queue for `USE_MOCKS=true`. Same answers every run.
class FakeReferralRepository implements ReferralRepository {
  FakeReferralRepository._(this._page, this._failure);

  factory FakeReferralRepository.empty() => FakeReferralRepository._(
    const ReferralPage(items: [], nextCursor: null),
    null,
  );

  factory FakeReferralRepository.withReferrals() => FakeReferralRepository._(
    ReferralPage(items: [referralA], nextCursor: null),
    null,
  );

  factory FakeReferralRepository.failing(AppFailure failure) =>
      FakeReferralRepository._(
        const ReferralPage(items: [], nextCursor: null),
        failure,
      );

  static final referralA = ReferralSummary(
    id: '00000000-0000-4000-8000-000000000031',
    caseId: '00000000-0000-4000-8000-000000000021',
    woredaId: '00000000-0000-4000-8000-000000000011',
    createdAt: DateTime.utc(2026, 12, 13, 9),
    cropName: 'Maize',
    symptoms: 'Leaf spots',
    status: ReferralCaseStatus.referred,
    photoId: null,
  );

  final ReferralPage _page;
  final AppFailure? _failure;
  int listCalls = 0;
  int replyCalls = 0;
  WorkerReply? _sent;
  String? _sentKey;

  @override
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20}) async {
    listCalls += 1;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final failure = _failure;
    if (failure != null) throw failure;
    return _page;
  }

  @override
  Future<ReferralSummary> getReferral(String referralId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final failure = _failure;
    if (failure != null) throw failure;
    if (referralId != referralA.id) {
      throw const AppFailure(FailureKind.notFound);
    }
    return referralA;
  }

  @override
  Future<WorkerReply> sendReply(
    String referralId, {
    required ReviewReplyAction action,
    required String message,
    required String idempotencyKey,
  }) async {
    replyCalls += 1;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final failure = _failure;
    if (failure != null) throw failure;
    final sent = _sent;
    if (sent != null && _sentKey == idempotencyKey) return sent;
    if (sent != null) throw const AppFailure(FailureKind.conflict);
    final reply = WorkerReply(
      id: '00000000-0000-4000-8000-000000000051',
      action: action,
      message: message,
      createdAt: DateTime.utc(2026, 12, 13, 12),
      caseId: referralA.caseId,
    );
    _sent = reply;
    _sentKey = idempotencyKey;
    return reply;
  }
}
