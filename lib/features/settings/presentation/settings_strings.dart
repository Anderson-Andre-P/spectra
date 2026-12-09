import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import 'settings_strings_en.dart';
import 'settings_strings_es.dart';
import 'settings_strings_pt.dart';

/// User-facing copy of the settings feature, one implementation per language.
/// Language names are shown in their own language, so they are constants.
abstract class SettingsStrings {
  const SettingsStrings();

  static SettingsStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const SettingsStringsPt(),
        AppLanguage.enUs => const SettingsStringsEn(),
        AppLanguage.es => const SettingsStringsEs(),
      };

  static const languagePtBr = 'Português (Brasil)';
  static const languageEnUs = 'English (US)';
  static const languageEs = 'Español';

  String get title;
  String get appearance;
  String get theme;
  String get themeLight;
  String get themeDark;
  String get system;
  String get language;
  String get helpAndInfo;
  String get helpCenter;
  String get terms;
  String get privacy;
  String get about;

  String get data;
  String get backgroundHistory;
  String get backgroundHistoryHint;
}
