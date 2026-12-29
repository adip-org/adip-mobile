import '../../../crop_reporting/data/models/crop_models.dart'
    show CorrectionVerdict;
import '../models/referral.dart';

abstract interface class ReferralRepository {
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20});
  Future<ReferralSummary> getReferral(String referralId);
  /// [correctionVerdict]/[correctedLabel]/[correctionNote] are the optional
  /// E03 correction (CR-009). The note is internal and never shown to the
  /// farmer.
  Future<WorkerReply> sendReply(
    String referralId, {
    required ReviewReplyAction action,
    required String message,
    required String idempotencyKey,
    CorrectionVerdict? correctionVerdict,
    String? correctedLabel,
    String? correctionNote,
  });
}
