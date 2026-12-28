import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

/// Flutter's built-in Material/Cupertino/Widgets delegates include Amharic (`am`)
/// but not Afan Oromo (`om`). These lightweight delegates fall back to English
/// framework chrome while keeping all FarmWise copy in Afan Oromo.
class _OmMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _OmMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(covariant _OmMaterialLocalizationsDelegate old) => false;
}

class _OmCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _OmCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(covariant _OmCupertinoLocalizationsDelegate old) => false;
}

class _OmWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _OmWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      GlobalWidgetsLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(covariant _OmWidgetsLocalizationsDelegate old) => false;
}

/// Complete delegate list supporting `en`, `am`, and `om`.
const List<LocalizationsDelegate<dynamic>> fwLocalizationsDelegates = [
  AppLocalizations.delegate,
  _OmMaterialLocalizationsDelegate(),
  _OmCupertinoLocalizationsDelegate(),
  _OmWidgetsLocalizationsDelegate(),
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

/// Supported app locales in display order.
const List<Locale> fwSupportedLocales = [
  Locale('en'),
  Locale('am'),
  Locale('om'),
];
