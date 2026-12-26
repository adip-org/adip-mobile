import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the access token lives. Only the session provider writes it.
abstract interface class TokenStorage {
  Future<String?> readToken();
  Future<DateTime?> readExpiry();
  Future<void> save({required String token, required DateTime expiresAt});
  Future<void> clear();
}

/// Android Keystore / Windows Credential storage with in-memory read caching
/// to avoid platform-channel IPC on every HTTP request.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _tokenKey = 'fw.accessToken';
  static const _expiryKey = 'fw.accessTokenExpiresAt';

  String? _cachedToken;
  bool _tokenLoaded = false;
  DateTime? _cachedExpiry;
  bool _expiryLoaded = false;

  @override
  Future<String?> readToken() async {
    if (_tokenLoaded) return _cachedToken;
    _cachedToken = await _storage.read(key: _tokenKey);
    _tokenLoaded = true;
    return _cachedToken;
  }

  @override
  Future<DateTime?> readExpiry() async {
    if (_expiryLoaded) return _cachedExpiry;
    final raw = await _storage.read(key: _expiryKey);
    _cachedExpiry = raw == null ? null : DateTime.tryParse(raw);
    _expiryLoaded = true;
    return _cachedExpiry;
  }

  @override
  Future<void> save({
    required String token,
    required DateTime expiresAt,
  }) async {
    _cachedToken = token;
    _tokenLoaded = true;
    _cachedExpiry = expiresAt;
    _expiryLoaded = true;
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(
      key: _expiryKey,
      value: expiresAt.toUtc().toIso8601String(),
    );
  }

  @override
  Future<void> clear() async {
    _cachedToken = null;
    _tokenLoaded = true;
    _cachedExpiry = null;
    _expiryLoaded = true;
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
