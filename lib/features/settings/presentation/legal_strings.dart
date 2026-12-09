import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import 'legal_document.dart';
import 'legal_strings_en.dart';
import 'legal_strings_es.dart';
import 'legal_strings_pt.dart';

/// Terms of use and privacy policy, one implementation per language.
abstract class LegalStrings {
  const LegalStrings();

  static LegalStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const LegalStringsPt(),
        AppLanguage.enUs => const LegalStringsEn(),
        AppLanguage.es => const LegalStringsEs(),
      };

  LegalDocument get terms;
  LegalDocument get privacy;
}
