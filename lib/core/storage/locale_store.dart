import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Supported language codes stored on this device. Not tied to an account.
const supportedLanguageCodes = ['en', 'am', 'om'];

abstract interface class LocaleStore {
  Future<String?> readCode();
  Future<void> saveCode(String code);
}

class SecureLocaleStore implements LocaleStore {
  SecureLocaleStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'fw.locale';

  @override
  Future<String?> readCode() => _storage.read(key: _key);

  @override
  Future<void> saveCode(String code) => _storage.write(key: _key, value: code);
}

/// In-memory store for tests.
class MemoryLocaleStore implements LocaleStore {
  MemoryLocaleStore([this.code]);

  String? code;

  @override
  Future<String?> readCode() async => code;

  @override
  Future<void> saveCode(String code) async => this.code = code;
}

final localeStoreProvider = Provider<LocaleStore>((ref) => SecureLocaleStore());
