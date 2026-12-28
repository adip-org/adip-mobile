import 'package:dio/dio.dart';

import '../../../../core/network/error_mapper.dart';
import '../models/account_profile.dart';
import 'account_repository.dart';

/// Real account repository (auth service, port 3001).
class HttpAccountRepository implements AccountRepository {
  HttpAccountRepository(this._dio);

  final Dio _dio;

  @override
  Future<AccountProfile> profile() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/me/profile');
      return AccountProfile.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<AccountProfile> updateProfile(ProfileUpdate changes) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '/me/profile',
        data: changes.toJson(),
      );
      return AccountProfile.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.post<void>(
        '/me/password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
