import 'package:dio/dio.dart';

import '../../../../core/network/dio_factory.dart';
import '../../../../core/network/error_mapper.dart';
import '../models/auth_models.dart';
import 'auth_repository.dart';

/// Real auth repository (auth service, port 3001).
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._dio);

  final Dio _dio;

  @override
  Future<AuthSession> login({
    required String phone,
    required String password,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/login/password',
        data: {'phone': phone, 'password': password},
        options: publicRequest(),
      );
      return AuthSession.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<AuthUser> currentUser() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/me');
      return AuthUser.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post<void>('/auth/logout');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<List<AdminArea>> listAreas({String? parentId}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/auth/areas',
        queryParameters: {'parentId': ?parentId},
        options: publicRequest(),
      );
      return [
        for (final item in res.data!['items'] as List)
          AdminArea.fromJson(item as Map<String, dynamic>),
      ];
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<AuthSession> registerFarmer(SignUpInput input) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/register/farmer',
        data: input.toJson(),
        options: publicRequest(),
      );
      return AuthSession.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> registerExtensionWorker(SignUpInput input) async {
    try {
      await _dio.post<void>(
        '/auth/register/extension-worker',
        data: input.toJson(),
        options: publicRequest(),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> requestPasswordReset({required String phone}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/auth/password-reset/request',
        data: {'phone': phone},
        options: publicRequest(),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> confirmPasswordReset({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _dio.post<void>(
        '/auth/password-reset/confirm',
        data: {'phone': phone, 'code': code, 'newPassword': newPassword},
        options: publicRequest(),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
