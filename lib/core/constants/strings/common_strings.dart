import 'package:flutter/widgets.dart';

import '../../error/failure.dart';
import '../../l10n/app_language.dart';
import 'common_strings_en.dart';
import 'common_strings_es.dart';
import 'common_strings_pt.dart';

/// User-facing strings shared by `core/widgets` and every feature, one
/// implementation per language. Feature-specific copy lives in each
/// feature's own `*_strings.dart`.
abstract class CommonStrings {
  const CommonStrings();

  /// The strings of the language the widget tree is showing.
  static CommonStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const CommonStringsPt(),
        AppLanguage.enUs => const CommonStringsEn(),
        AppLanguage.es => const CommonStringsEs(),
      };

  String get back;

  /// The hint that tells the user which [code] to report.
  String errorCode(String code);

  /// The text for [f]; the switch is exhaustive over every [Failure].
  String failure(Failure f) => switch (f) {
    UnexpectedFailure() => unexpectedFailure,
    UnavailableFailure() => unavailableFailure,
  };

  String get unexpectedFailure;
  String get unavailableFailure;
}
