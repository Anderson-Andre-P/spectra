import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import 'home_strings_en.dart';
import 'home_strings_es.dart';
import 'home_strings_pt.dart';

/// User-facing copy of the home feature, one implementation per language:
/// the labels of the tabs.
abstract class HomeStrings {
  const HomeStrings();

  static HomeStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const HomeStringsPt(),
        AppLanguage.enUs => const HomeStringsEn(),
        AppLanguage.es => const HomeStringsEs(),
      };

  String get tabDashboard;
  String get tabHardware;
  String get tabSensors;
  String get tabSystem;
}
