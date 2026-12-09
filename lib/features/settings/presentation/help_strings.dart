import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import '../application/faq_item.dart';
import 'help_strings_en.dart';
import 'help_strings_es.dart';
import 'help_strings_pt.dart';

/// Copy of the help center, one implementation per language.
abstract class HelpStrings {
  const HelpStrings();

  static HelpStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const HelpStringsPt(),
        AppLanguage.enUs => const HelpStringsEn(),
        AppLanguage.es => const HelpStringsEs(),
      };

  String get title;
  String get heading;
  String get subtitle;
  String get searchHint;
  String get sectionTitle;
  String get expandAll;
  String get collapseAll;
  String get emptyTitle;
  String get emptyMessage;
  String get contactTitle;
  String get contactBody;
  String get contactButton;
  String get linkedIn;

  /// Shown when no app can open the e-mail or the link.
  String get cannotOpen;

  /// The questions; ids are stable across languages.
  List<FaqItem> get faq;
}
