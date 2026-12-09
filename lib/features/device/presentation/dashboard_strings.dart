import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import '../domain/entities/dashboard_period.dart';
import 'dashboard_strings_en.dart';
import 'dashboard_strings_es.dart';
import 'dashboard_strings_pt.dart';

/// User-facing copy of the Home dashboard, one implementation per language.
/// The period labels are the same in every language.
abstract class DashboardStrings {
  const DashboardStrings();

  static DashboardStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const DashboardStringsPt(),
        AppLanguage.enUs => const DashboardStringsEn(),
        AppLanguage.es => const DashboardStringsEs(),
      };

  /// `1 min`, `5 min`, `30 min`, `1 h`.
  static String period(DashboardPeriod p) => switch (p) {
    DashboardPeriod.oneMinute => '1 min',
    DashboardPeriod.fiveMinutes => '5 min',
    DashboardPeriod.thirtyMinutes => '30 min',
    DashboardPeriod.oneHour => '1 h',
  };

  /// The start of a chart's time axis: `−5 min`.
  static String ago(DashboardPeriod p) => '−${period(p)}';

  /// The end of a chart's time axis.
  String get now;

  /// In place of a plot with too little data.
  String get collecting;

  /// In place of the plot of a reading this phone never gives.
  String get unavailableHere;

  /// `mín. 19 % · máx. 51 %`.
  String range(String min, String max);

  /// Under the storage reading: `de 256 GB · 114 GB livres`.
  String storageCaption(String total, String free);

  /// Title of the internal storage card.
  String get internalStorage;

  /// Caption of the SD card's card when the phone has none.
  String get noSdCard;

  /// What a screen reader says for a chart card: `CPU, 37 %, últimos 5 min`.
  String chartSemantics(String title, String value, DashboardPeriod p);
}
