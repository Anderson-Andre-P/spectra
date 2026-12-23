import 'system_strings.dart';

class SystemStringsEn extends SystemStrings {
  const SystemStringsEn();

  @override
  String get securityTitle => 'Security';
  @override
  String get verifiedBoot => 'Verified boot';
  @override
  String get encryption => 'Encryption';
  @override
  String get encryptionFile => 'File-based';
  @override
  String get encryptionBlock => 'Full disk';
  @override
  String get encryptionNone => 'Off';
  @override
  String get bootGreen => 'Green';
  @override
  String get bootYellow => 'Yellow';
  @override
  String get bootOrange => 'Orange';
  @override
  String get bootRed => 'Red';
  @override
  String get identifiers => 'Identifiers';
  @override
  String get buildFingerprint => 'Build fingerprint';
  @override
  String get screen => 'Screen';
  @override
  String get density => 'Density';
  @override
  String get connected => 'Connected';
  @override
  String get addresses => 'Addresses';
  @override
  String get radios => 'Radios';
  @override
  String get radiosActive => 'active';
  @override
  String get radiosDetail => 'Wi-Fi · Bluetooth · NFC · GPS and more';
  @override
  String get radioOn => 'On';
  @override
  String get radioOff => 'Off';
  @override
  String get gps => 'GPS';
  @override
  String get uwbName => 'Ultra wideband';
  @override
  String get installedApps => 'Installed apps';
  @override
  String get appsWord => 'apps';
  @override
  String get userApps => 'User apps';
  @override
  String get systemApps => 'System apps';
  @override
  String get flutterApps => 'Flutter';
  @override
  String get largestApps => 'Largest apps';
  @override
  String get bySize => 'by APK size';
  @override
  String get allApps => 'All apps';
  @override
  List<String> get monthsShort => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  @override
  String get playServicesShort => 'Play Services';
  @override
  String get locale => 'Locale';
  @override
  String get ipv4 => 'IPv4';
  @override
  String get ipv6 => 'IPv6';
  @override
  String get gateway => 'Gateway';
  @override
  String get leAudio => 'LE Audio';
  @override
  String nfcDetail(bool hce) => hce ? 'Reader · HCE' : 'Reader';
  @override
  String channel(int n) => 'Channel $n';
  @override
  String ghz(String value) => '$value GHz';
  @override
  String mbps(int speed) => '$speed Mbps';
  @override
  String apiLine(int api, String? name) =>
      name == null ? 'API $api' : 'API $api · $name';
  @override
  String simCount(int n) => n == 1 ? '1 SIM' : '$n SIMs';
  @override
  String signalDbm(int dbm) => 'Signal $dbm dBm';
  @override
  String get uptimeCaption =>
      'Counts since the last restart: the phone keeps no earlier history.';
  @override
  String get weekdayInitials => 'MTWTFSS';
}
