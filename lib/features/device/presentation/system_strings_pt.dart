import 'system_strings.dart';

class SystemStringsPt extends SystemStrings {
  const SystemStringsPt();

  @override
  String get securityTitle => 'Segurança';
  @override
  String get verifiedBoot => 'Boot verificado';
  @override
  String get encryption => 'Criptografia';
  @override
  String get encryptionFile => 'Por arquivo';
  @override
  String get encryptionBlock => 'Disco inteiro';
  @override
  String get encryptionNone => 'Desativada';
  @override
  String get bootGreen => 'Verde';
  @override
  String get bootYellow => 'Amarelo';
  @override
  String get bootOrange => 'Laranja';
  @override
  String get bootRed => 'Vermelho';
  @override
  String get identifiers => 'Identificadores';
  @override
  String get buildFingerprint => 'Impressão digital do build';
  @override
  String get screen => 'Tela';
  @override
  String get density => 'Densidade';
  @override
  String get connected => 'Conectado';
  @override
  String get addresses => 'Endereços';
  @override
  String get radios => 'Rádios';
  @override
  String get radiosActive => 'ativos';
  @override
  String get radiosDetail => 'Wi-Fi · Bluetooth · NFC · GPS e mais';
  @override
  String get radioOn => 'Ligado';
  @override
  String get radioOff => 'Desligado';
  @override
  String get gps => 'GPS';
  @override
  String get uwbName => 'Banda ultralarga';
  @override
  String get installedApps => 'Apps instalados';
  @override
  String get appsWord => 'apps';
  @override
  String get userApps => 'Apps do usuário';
  @override
  String get systemApps => 'Apps do sistema';
  @override
  String get flutterApps => 'Flutter';
  @override
  String get largestApps => 'Maiores apps';
  @override
  String get bySize => 'por tamanho do APK';
  @override
  String get allApps => 'Todos os apps';
  @override
  List<String> get monthsShort => const [
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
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
  String get gateway => 'Gateway';
  @override
  String get leAudio => 'LE Audio';
  @override
  String nfcDetail(bool hce) => hce ? 'Leitor · HCE' : 'Leitor';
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
  String signalDbm(int dbm) => 'Sinal $dbm dBm';
  @override
  String get uptimeCaption =>
      'Conta desde a última reinicialização: o celular não guarda o histórico anterior.';
  @override
  String get weekdayInitials => 'STQQSSD';
}
