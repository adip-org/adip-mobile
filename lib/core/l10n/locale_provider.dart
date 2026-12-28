import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/locale_store.dart';

/// App-wide runtime locale persisted on the device (`en`, `am`, `om`).
final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  static const fallback = Locale('en');

  bool _userChanged = false;

  @override
  Locale build() {
    _userChanged = false;
    Future.microtask(_restore);
    return fallback;
  }

  Future<void> _restore() async {
    final activeRef = ref;
    final saved = await ref.read(localeStoreProvider).readCode();
    if (!activeRef.mounted || _userChanged) return;
    if (saved != null && supportedLanguageCodes.contains(saved)) {
      state = Locale(saved);
    }
  }

  Future<void> setLocale(Locale locale) async {
    final code = supportedLanguageCodes.contains(locale.languageCode)
        ? locale.languageCode
        : fallback.languageCode;
    _userChanged = true;
    state = Locale(code);
    await ref.read(localeStoreProvider).saveCode(code);
  }
}
