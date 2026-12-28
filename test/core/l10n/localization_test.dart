import 'package:adip_mobile/app/router.dart';
import 'package:adip_mobile/core/l10n/locale_provider.dart';
import 'package:adip_mobile/core/storage/locale_store.dart';
import 'package:adip_mobile/core/storage/onboarding_store.dart';
import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/core/widgets/fw_language_button.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/features/auth/presentation/screens/language_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:adip_mobile/l10n/om_fallback_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth.dart';

void main() {
  test('localeProvider restores saved locale and persists changes', () async {
    final store = MemoryLocaleStore('om');
    final container = ProviderContainer.test(
      overrides: [localeStoreProvider.overrideWithValue(store)],
    );
    container.listen(localeProvider, (_, _) {});
    expect(container.read(localeProvider), const Locale('en'));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(localeProvider), const Locale('om'));

    await container.read(localeProvider.notifier).setLocale(const Locale('am'));
    expect(container.read(localeProvider), const Locale('am'));
    expect(store.code, 'am');
  });

  test('localeProvider falls back to en for unsupported codes', () async {
    final store = MemoryLocaleStore();
    final container = ProviderContainer.test(
      overrides: [localeStoreProvider.overrideWithValue(store)],
    );
    await container.read(localeProvider.notifier).setLocale(const Locale('fr'));
    expect(container.read(localeProvider), const Locale('en'));
    expect(store.code, 'en');
  });

  testWidgets('switches live between English, Amharic, and Afan Oromo', (
    tester,
  ) async {
    final store = MemoryLocaleStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localeStoreProvider.overrideWithValue(store)],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            locale: ref.watch(localeProvider),
            localizationsDelegates: fwLocalizationsDelegates,
            supportedLocales: fwSupportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                appBar: AppBar(actions: const [FwLanguageButton()]),
                body: Text(AppLocalizations.of(context).a01Title),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);

    await tester.tap(find.byKey(FwLanguageButton.buttonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fw-lang-am')));
    await tester.pumpAndSettle();
    expect(find.text('ይግቡ'), findsOneWidget);
    expect(store.code, 'am');

    await tester.tap(find.byKey(FwLanguageButton.buttonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fw-lang-om')));
    await tester.pumpAndSettle();
    expect(find.text('Seenaa'), findsOneWidget);
    expect(store.code, 'om');
  });

  testWidgets(
    'first-launch flow goes language -> onboarding -> login and saves choice',
    (tester) async {
      final localeStore = MemoryLocaleStore();
      final onboardingStore = MemoryOnboardingStore(seen: false);
      final tokens = MemoryTokenStorage();
      await tester.pumpWidget(
        ProviderScope(
          overrides: authOverrides(
            ScriptedAuthRepository(),
            tokens,
            onboarding: onboardingStore,
            localeStore: localeStore,
          ),
          child: Consumer(
            builder: (context, ref, _) => MaterialApp.router(
              locale: ref.watch(localeProvider),
              localizationsDelegates: fwLocalizationsDelegates,
              supportedLocales: fwSupportedLocales,
              routerConfig: ref.watch(routerProvider),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Lands on LanguageScreen first
      expect(find.byType(LanguageScreen), findsOneWidget);
      expect(find.text('Choose your language'), findsOneWidget);

      // Selecting Afan Oromo previews immediately
      await tester.tap(find.byKey(LanguageScreen.optionKey('om')));
      await tester.pumpAndSettle();
      expect(find.text('Afaan keessan filadhaa'), findsOneWidget);

      // Continue moves to O1 onboarding in Afan Oromo
      await tester.tap(find.byKey(LanguageScreen.continueKey));
      await tester.pumpAndSettle();
      expect(localeStore.code, 'om');
      expect(find.byType(LanguageScreen), findsNothing);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      final session = container.read(sessionProvider);
      expect(session, isA<SignedOut>());
      expect((session as SignedOut).needsLanguage, isFalse);
      expect(session.firstRun, isTrue);
      expect(redirectFor(session, Routes.startup), Routes.onboarding);
    },
  );
}
