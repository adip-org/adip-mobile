import '../models/referral.dart';

abstract interface class ReferralRepository {
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20});
  Future<ReferralSummary> getReferral(String referralId);
  Future<WorkerReply> sendReply(
    String referralId, {
    required ReviewReplyAction action,
    required String message,
    required String idempotencyKey,
  });
}
