import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import 'about_strings_en.dart';
import 'about_strings_es.dart';
import 'about_strings_pt.dart';

/// Copy of the About screen, one implementation per language.
abstract class AboutStrings {
  const AboutStrings();

  static AboutStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const AboutStringsPt(),
        AppLanguage.enUs => const AboutStringsEn(),
        AppLanguage.es => const AboutStringsEs(),
      };

  /// The product name; not translated.
  static const appName = 'Spectra';

  /// Shown where the platform gave no value.
  static const unavailable = '—';

  String get title;
  String get description;
  String get privacyNote;
  String get versionLabel;
  String get buildLabel;
  String get dataLabel;
  String get dataValue;
  String get serverLabel;
  String get serverValue;
  String get developerLabel;
  String get licenses;

  /// "Spectra v1.0.0".
  String versionLine(String version);

  /// "Build 1".
  String buildLine(String build);
}
