import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the access token lives. Only the session provider writes it.
abstract interface class TokenStorage {
  Future<String?> readToken();
  Future<DateTime?> readExpiry();
  Future<void> save({required String token, required DateTime expiresAt});
  Future<void> clear();
}

/// Android Keystore-backed storage (flutter_secure_storage).
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _tokenKey = 'fw.accessToken';
  static const _expiryKey = 'fw.accessTokenExpiresAt';

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<DateTime?> readExpiry() async {
    final raw = await _storage.read(key: _expiryKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> save({
    required String token,
    required DateTime expiresAt,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(
      key: _expiryKey,
      value: expiresAt.toUtc().toIso8601String(),
    );
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _expiryKey);
  }
}

/// In-memory storage for tests and mock mode.
class MemoryTokenStorage implements TokenStorage {
  String? _token;
  DateTime? _expiry;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<DateTime?> readExpiry() async => _expiry;

  @override
  Future<void> save({
    required String token,
    required DateTime expiresAt,
  }) async {
    _token = token;
    _expiry = expiresAt;
  }

  @override
  Future<void> clear() async {
    _token = null;
    _expiry = null;
  }
}

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);
