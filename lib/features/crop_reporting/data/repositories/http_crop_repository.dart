import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/network/error_mapper.dart';
import '../models/crop_models.dart';
import 'crop_repository.dart';

/// Real Dio implementation against `CROP_BASE_URL` (port 3002, base `/v1`).
class HttpCropRepository implements CropRepository {
  HttpCropRepository(this._dio);

  final Dio _dio;
  static const int _maxPhotoCacheEntries = 40;
  final Map<String, Uint8List> _photoCache = {};

  @override
  Future<LookupPage> listAdminAreas({String? cursor, int limit = 20}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/admin-areas',
        queryParameters: {'limit': limit, 'cursor': ?cursor},
      );
      return LookupPage.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<List<AssignedLocation>> listAssignedLocations() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/admin-areas/assigned');
      final items = res.data?['items'] as List? ?? const [];
      return [
        for (final item in items)
          AssignedLocation.fromJson(item as Map<String, dynamic>),
      ];
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<LookupPage> listCrops({String? cursor, int limit = 20}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/crops',
        queryParameters: {'limit': limit, 'cursor': ?cursor},
      );
      return LookupPage.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<CropCase> createCase(CaseInput input, {String? idempotencyKey}) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/cases',
        data: input.toJson(),
        options: idempotencyKey != null
            ? Options(headers: {'Idempotency-Key': idempotencyKey})
            : null,
      );
      return CropCase.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<CropCase> updateCase(String caseId, CaseInput input) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/cases/$caseId',
        data: input.toJson(),
      );
      return CropCase.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<CropCase> updateSymptoms(String caseId, String symptoms) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '/cases/$caseId',
        data: {'symptoms': symptoms.trim()},
      );
      return CropCase.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> deleteCase(String caseId) async {
    try {
      await _dio.delete<void>('/cases/$caseId');
      _photoCache.removeWhere((key, _) => key.startsWith('$caseId:'));
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<CropCase> uploadPhoto(
    String caseId,
    PhotoSelection photo,
    String idempotencyKey,
  ) async {
    try {
      final form = FormData.fromMap({
        'photo': MultipartFile.fromBytes(
          photo.bytes,
          filename: photo.fileName,
          contentType: DioMediaType.parse(photo.mimeType),
        ),
      });
      final res = await _dio.post<Map<String, dynamic>>(
        '/cases/$caseId/photos',
        data: form,
        options: Options(
          headers: {'Idempotency-Key': idempotencyKey},
          sendTimeout: const Duration(seconds: 90),
          receiveTimeout: const Duration(seconds: 90),
        ),
      );
      return CropCase.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/cases',
        queryParameters: {'limit': limit, 'cursor': ?cursor},
      );
      return CasePage.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<CropCase> getCase(String caseId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/cases/$caseId');
      return CropCase.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<CropCase> referCase(String caseId, String idempotencyKey) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/cases/$caseId/refer',
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      );
      return CropCase.fromJson(res.data!);
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<Uint8List> fetchPhotoBytes(String caseId, String photoId) async {
    final cacheKey = '$caseId:$photoId';
    final cached = _photoCache.remove(cacheKey);
    if (cached != null) {
      // Refresh LRU order.
      _photoCache[cacheKey] = cached;
      return cached;
    }
    try {
      final res = await _dio.get<List<int>>(
        '/cases/$caseId/photos/$photoId',
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = Uint8List.fromList(res.data!);
      if (_photoCache.length >= _maxPhotoCacheEntries) {
        _photoCache.remove(_photoCache.keys.first);
      }
      _photoCache[cacheKey] = bytes;
      return bytes;
    } on Object catch (e) {
      throw mapDioError(e);
    }
  }
}
