import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Remembers that this device has seen onboarding (O1–O3), so it shows only on
/// first launch. Not tied to an account: signing out does not show it again.
abstract interface class OnboardingStore {
  Future<bool> isSeen();
  Future<void> markSeen();
}

class SecureOnboardingStore implements OnboardingStore {
  SecureOnboardingStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'fw.onboardingSeen';

  @override
  Future<bool> isSeen() async => await _storage.read(key: _key) == 'true';

  @override
  Future<void> markSeen() => _storage.write(key: _key, value: 'true');
}

/// In-memory store for tests.
class MemoryOnboardingStore implements OnboardingStore {
  MemoryOnboardingStore({this.seen = false});

  bool seen;

  @override
  Future<bool> isSeen() async => seen;

  @override
  Future<void> markSeen() async => seen = true;
}

final onboardingStoreProvider = Provider<OnboardingStore>(
  (ref) => SecureOnboardingStore(),
);
