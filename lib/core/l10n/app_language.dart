import 'package:flutter/widgets.dart';

/// The languages the app speaks. Anything else falls back to [enUs].
enum AppLanguage {
  ptBr(Locale('pt', 'BR'), 'pt_BR'),
  enUs(Locale('en', 'US'), 'en_US'),
  es(Locale('es'), 'es');

  const AppLanguage(this.locale, this.intlName);

  /// The Flutter locale of this language.
  final Locale locale;

  /// The name `package:intl` knows this language by.
  final String intlName;

  static List<Locale> get supportedLocales => [
    for (final l in values) l.locale,
  ];

  /// The language for [locale] by its language code (`pt_PT` is [ptBr],
  /// `es_MX` is [es]); an unsupported or missing one is [enUs].
  static AppLanguage fromLocale(Locale? locale) =>
      switch (locale?.languageCode) {
        'pt' => ptBr,
        'es' => es,
        _ => enUs,
      };

  /// The language the widget tree is showing right now.
  static AppLanguage of(BuildContext context) =>
      fromLocale(Localizations.localeOf(context));
}
