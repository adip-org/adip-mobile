import '../models/referral.dart';

abstract interface class ReferralRepository {
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20});
}
