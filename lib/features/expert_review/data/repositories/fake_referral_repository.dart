import '../../../crop_reporting/data/models/crop_models.dart';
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
    photoId: '00000000-0000-4000-8000-000000000201',
    reason: 'ai_uncertain',
    assessment: const AssessmentSnapshot(
      outcome: AssessmentOutcome.uncertain,
      label: 'Leaf discoloration',
      confidence: 0.42,
    ),
  );

  ReferralPage _page;
  final AppFailure? _failure;
  int listCalls = 0;
  int replyCalls = 0;
  final Map<String, WorkerReply> _sentByReferral = {};
  final Map<String, String> _sentKeys = {};

  @override
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20}) async {
    listCalls += 1;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final failure = _failure;
    if (failure != null) throw failure;
    final all = _page.items;
    final start = (int.tryParse(cursor ?? '') ?? 0).clamp(0, all.length);
    final end = (start + limit).clamp(0, all.length);
    return ReferralPage(
      items: all.sublist(start, end),
      nextCursor: end < all.length ? '$end' : null,
    );
  }

  @override
  Future<ReferralSummary> getReferral(String referralId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final failure = _failure;
    if (failure != null) throw failure;
    final item = _page.items.where((item) => item.id == referralId).firstOrNull;
    if (item == null) {
      throw const AppFailure(FailureKind.notFound);
    }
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
    replyCalls += 1;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final failure = _failure;
    if (failure != null) throw failure;
    final item = _page.items.where((item) => item.id == referralId).firstOrNull;
    if (item == null) throw const AppFailure(FailureKind.notFound);
    final sent = _sentByReferral[referralId];
    if (sent != null && _sentKeys[referralId] == idempotencyKey) return sent;
    if (sent != null) throw const AppFailure(FailureKind.conflict);
    final reply = WorkerReply(
      id: '00000000-0000-4000-8000-000000000051',
      action: action,
      message: message,
      createdAt: DateTime.utc(2026, 12, 13, 12),
      caseId: item.caseId,
      correctionVerdict: correctionVerdict,
      correctedLabel: correctedLabel,
    );
    _page = ReferralPage(
      nextCursor: _page.nextCursor,
      items: [
        for (final row in _page.items)
          if (row.id != item.id)
            row
          else
            ReferralSummary(
              id: item.id,
              caseId: item.caseId,
              woredaId: item.woredaId,
              createdAt: item.createdAt,
              cropName: item.cropName,
              symptoms: item.symptoms,
              status: ReferralCaseStatus.answered,
              photoId: item.photoId,
              reason: item.reason,
              assessment: item.assessment,
              workerReply: WorkerReplySnapshot(
                id: reply.id,
                caseId: reply.caseId,
                action: ReplyAction.fromWire(reply.action.wire),
                message: reply.message,
                createdAt: reply.createdAt,
                correctionVerdict: reply.correctionVerdict,
                correctedLabel: reply.correctedLabel,
              ),
            ),
      ],
    );
    _sentByReferral[referralId] = reply;
    _sentKeys[referralId] = idempotencyKey;
    return reply;
  }
}
