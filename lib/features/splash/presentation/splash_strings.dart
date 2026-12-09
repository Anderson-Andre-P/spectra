import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import 'splash_strings_en.dart';
import 'splash_strings_es.dart';
import 'splash_strings_pt.dart';

/// User-facing copy of the splash feature, one implementation per language.
abstract class SplashStrings {
  const SplashStrings();

  /// The product name; not a word, so it is not translated.
  static const name = 'Spectra';

  static SplashStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const SplashStringsPt(),
        AppLanguage.enUs => const SplashStringsEn(),
        AppLanguage.es => const SplashStringsEs(),
      };

  String get tagline;
}
