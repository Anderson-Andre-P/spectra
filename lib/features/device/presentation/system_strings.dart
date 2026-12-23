import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import 'system_strings_en.dart';
import 'system_strings_es.dart';
import 'system_strings_pt.dart';

/// Copy of the redesigned system tabs (System, Device, Network, Wireless,
/// Apps), one implementation per language. The older labels stay in
/// `DeviceStrings`.
abstract class SystemStrings {
  const SystemStrings();

  static SystemStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const SystemStringsPt(),
        AppLanguage.enUs => const SystemStringsEn(),
        AppLanguage.es => const SystemStringsEs(),
      };

  String get securityTitle;
  String get verifiedBoot;
  String get encryption;
  String get encryptionFile;
  String get encryptionBlock;
  String get encryptionNone;
  String get bootGreen;
  String get bootYellow;
  String get bootOrange;
  String get bootRed;
  String get identifiers;
  String get buildFingerprint;
  String get screen;
  String get density;
  String get connected;
  String get addresses;
  String get radios;
  String get radiosActive;
  String get radiosDetail;
  String get radioOn;
  String get radioOff;
  String get gps;
  String get uwbName;
  String get installedApps;
  String get appsWord;
  String get userApps;
  String get systemApps;
  String get flutterApps;
  String get largestApps;
  String get bySize;
  String get allApps;

  /// Abbreviated month names, January first.
  List<String> get monthsShort;
  String get playServicesShort;
  String get locale;
  String get ipv4;
  String get ipv6;
  String get gateway;
  String get leAudio;
  String nfcDetail(bool hce);
  String channel(int n);
  String ghz(String value);
  String mbps(int speed);
  String apiLine(int api, String? name);
  String simCount(int n);
  String signalDbm(int dbm);

  /// The uptime card's note: the bars count since the last restart.
  String get uptimeCaption;

  /// Seven letters, Monday first: the day under each uptime bar.
  String get weekdayInitials;
}
