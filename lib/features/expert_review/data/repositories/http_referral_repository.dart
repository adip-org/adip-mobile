import 'package:dio/dio.dart';

import '../../../../core/network/error_mapper.dart';
import '../../../crop_reporting/data/models/crop_models.dart'
    show CorrectionVerdict;
import '../models/referral.dart';
import 'referral_repository.dart';

/// Real client for expert-review (port 3004, base URL already ends in `/v1`).
class HttpReferralRepository implements ReferralRepository {
  HttpReferralRepository(this._dio);

  final Dio _dio;

  @override
  Future<ReferralPage> listReferrals({String? cursor, int limit = 20}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/worker/referrals',
        queryParameters: {'limit': limit, 'cursor': ?cursor},
      );
      return ReferralPage.fromJson(res.data!);
    } on Object catch (error) {
      throw mapDioError(error);
    }
  }

  @override
  Future<ReferralSummary> getReferral(String referralId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/worker/referrals/$referralId',
      );
      return ReferralSummary.fromJson(res.data!);
    } on Object catch (error) {
      throw mapDioError(error);
    }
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
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/worker/referrals/$referralId/reply',
        data: {
          'action': action.wire,
          'message': message,
          'correctionVerdict': ?correctionVerdict?.wire,
          'correctedLabel': ?correctedLabel,
          'correctionNote': ?correctionNote,
        },
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      );
      return WorkerReply.fromJson(res.data!);
    } on Object catch (error) {
      throw mapDioError(error);
    }
  }
}
