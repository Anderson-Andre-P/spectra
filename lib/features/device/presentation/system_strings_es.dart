import 'system_strings.dart';

class SystemStringsEs extends SystemStrings {
  const SystemStringsEs();

  @override
  String get securityTitle => 'Seguridad';
  @override
  String get verifiedBoot => 'Arranque verificado';
  @override
  String get encryption => 'Cifrado';
  @override
  String get encryptionFile => 'Por archivo';
  @override
  String get encryptionBlock => 'Disco completo';
  @override
  String get encryptionNone => 'Desactivado';
  @override
  String get bootGreen => 'Verde';
  @override
  String get bootYellow => 'Amarillo';
  @override
  String get bootOrange => 'Naranja';
  @override
  String get bootRed => 'Rojo';
  @override
  String get identifiers => 'Identificadores';
  @override
  String get buildFingerprint => 'Huella del build';
  @override
  String get screen => 'Pantalla';
  @override
  String get density => 'Densidad';
  @override
  String get connected => 'Conectado';
  @override
  String get addresses => 'Direcciones';
  @override
  String get radios => 'Radios';
  @override
  String get radiosActive => 'activos';
  @override
  String get radiosDetail => 'Wi-Fi · Bluetooth · NFC · GPS y más';
  @override
  String get radioOn => 'Activado';
  @override
  String get radioOff => 'Desactivado';
  @override
  String get gps => 'GPS';
  @override
  String get uwbName => 'Banda ultraancha';
  @override
  String get installedApps => 'Apps instaladas';
  @override
  String get appsWord => 'apps';
  @override
  String get userApps => 'Apps del usuario';
  @override
  String get systemApps => 'Apps del sistema';
  @override
  String get flutterApps => 'Flutter';
  @override
  String get largestApps => 'Apps más grandes';
  @override
  String get bySize => 'por tamaño del APK';
  @override
  String get allApps => 'Todas las apps';
  @override
  List<String> get monthsShort => const [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];
  @override
  String get playServicesShort => 'Play Services';
  @override
  String get locale => 'Idioma';
  @override
  String get ipv4 => 'IPv4';
  @override
  String get ipv6 => 'IPv6';
  @override
  String get gateway => 'Puerta de enlace';
  @override
  String get leAudio => 'LE Audio';
  @override
  String nfcDetail(bool hce) => hce ? 'Lector · HCE' : 'Lector';
  @override
  String channel(int n) => 'Canal $n';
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
  String signalDbm(int dbm) => 'Señal $dbm dBm';
  @override
  String get uptimeCaption =>
      'Cuenta desde el último reinicio: el teléfono no guarda un historial anterior.';
  @override
  String get weekdayInitials => 'LMXJVSD';
}
