import 'device_strings.dart';

/// [DeviceStrings] in Brazilian Portuguese.
final class DeviceStringsPt extends DeviceStrings {
  const DeviceStringsPt();

  // Shared
  @override
  String get yes => 'Sim';
  @override
  String get no => 'Não';
  @override
  String get supported => 'Compatível';
  @override
  String get notSupported => 'Não compatível';
  @override
  String get enabled => 'Ativado';
  @override
  String get disabled => 'Desativado';
  @override
  String get retry => 'Tentar de novo';
  @override
  String get errorTitle => 'Não foi possível ler';
  @override
  String get noReading => 'Sem leitura';

  // Home
  @override
  String get settings => 'Configurações';

  @override
  String get yourDevice => 'Seu aparelho';
  @override
  String ram(String size) => '$size de RAM';
  @override
  String api(int level) => 'API $level';
  @override
  String android(String version) => 'Android $version';
  @override
  String cores(int n) => n == 1 ? '1 núcleo' : '$n núcleos';
  @override
  String homeSubtitle(String model, String android, String? uptime) =>
      uptime == null
      ? '$model · $android'
      : '$model · $android · ligado há $uptime';
  @override
  String get cpu => 'CPU';
  @override
  String get gpu => 'GPU';
  @override
  String get ramLabel => 'RAM';
  @override
  String get battery => 'Bateria';
  @override
  String get temperature => 'Temperatura';
  @override
  String get storage => 'Armazenamento';
  @override
  String ofTotal(String total) => 'de $total';

  // Hardware list
  @override
  String get hardwareTitle => 'Hardware';
  @override
  String get memory => 'Memória';
  @override
  String get display => 'Tela';
  @override
  String get camera => 'Câmera';
  @override
  String get thermal => 'Térmico';

  // Detail titles
  @override
  String get cpuCores => 'Núcleos';
  @override
  String get sensors => 'Sensores';
  @override
  String get systemTitle => 'Sistema';

  // CPU
  @override
  String get chipset => 'Chipset';
  @override
  String get architecture => 'Arquitetura';
  @override
  String get coresLabel => 'Núcleos';
  @override
  String get governor => 'Governor';
  @override
  String get frequency => 'Frequência';
  @override
  String get abis => 'ABIs';
  @override
  String get cpuUsageChart => 'Uso da CPU';
  @override
  String get cpuLoadChart => 'Carga da CPU';
  @override
  String get cpuOwn => 'CPU do app';
  @override
  String get cpuOwnChart => 'Uso de CPU deste app';
  @override
  String get cpuOwnCaption => 'só este app, não o aparelho todo';
  @override
  String get perCoreFrequency => 'Frequência por núcleo';
  @override
  String seeAllCores(int n) => 'Ver os $n núcleos ao vivo';
  @override
  String get bit64 => '64 bits';
  @override
  String get bit32 => '32 bits';
  @override
  String coreName(int index, String? model) =>
      model == null ? 'Núcleo $index' : 'Núcleo $index · $model';
  @override
  String get coreOffline => 'Desligado';

  // GPU
  @override
  String get usage => 'Uso';
  @override
  String get renderer => 'Renderizador';
  @override
  String get vendor => 'Fabricante';
  @override
  String get openGl => 'OpenGL ES';
  @override
  String get vulkan => 'Vulkan';
  @override
  String get glExtensions => 'Extensões GL';
  @override
  String get gpuUsageChart => 'Uso da GPU';
  @override
  String maxFrequency(String value) => 'máx. $value';

  // Memory
  @override
  String get swap => 'Swap';
  @override
  String get totalRam => 'RAM total';
  @override
  String get inUse => 'Em uso';
  @override
  String get cached => 'Em cache';
  @override
  String get available => 'Disponível';
  @override
  String get perAppLimit => 'Limite por app';
  @override
  String get type => 'Tipo';
  @override
  String get speed => 'Velocidade';
  @override
  String get jvmHeap => 'Heap da JVM';

  // Storage
  @override
  String get used => 'Usado';
  @override
  String get free => 'Livre';
  @override
  String percentAvailable(String percent) => '$percent disponível';
  @override
  String get fileSystem => 'Sistema de arquivos';
  @override
  String get encryption => 'Criptografia';
  @override
  String get sdCard => 'Cartão SD';
  @override
  String get notAvailable => 'Indisponível';

  // Battery
  @override
  String get level => 'Nível';
  @override
  String get health => 'Saúde';
  @override
  String get voltage => 'Tensão';
  @override
  String get current => 'Corrente';
  @override
  String get power => 'Potência';
  @override
  String get currentCapacity => 'Capacidade atual';
  @override
  String get designCapacity => 'Capacidade de projeto';
  @override
  String get technology => 'Tecnologia';
  @override
  String get cycles => 'Ciclos';
  @override
  String get charging => 'Carregando';
  @override
  String get discharging => 'Descarregando';
  @override
  String get full => 'Cheia';
  @override
  String get notCharging => 'Sem carregar';
  @override
  String get unknown => 'Desconhecido';
  @override
  String healthValue(String state, String? percent) =>
      percent == null ? state : '$state · $percent';
  @override
  String get healthGood => 'Boa';
  @override
  String get healthOverheat => 'Superaquecida';
  @override
  String get healthDead => 'Inutilizada';
  @override
  String get healthOverVoltage => 'Sobretensão';
  @override
  String get healthFailure => 'Falha';
  @override
  String get healthCold => 'Fria';

  // Display
  @override
  String get resolution => 'Resolução';
  @override
  String get density => 'Densidade';
  @override
  String get refreshRate => 'Taxa de atualização';
  @override
  String get hdr => 'HDR';
  @override
  String get size => 'Tamanho';
  @override
  String get aspectRatio => 'Proporção';
  @override
  String get colorGamut => 'Gama de cores';
  @override
  String get wideGamut => 'Ampla (Display P3)';
  @override
  String get standardGamut => 'Padrão (sRGB)';
  @override
  String get brightness => 'Brilho';
  @override
  String get screenTimeout => 'Tempo de tela';
  @override
  String get noHdr => 'Sem HDR';
  @override
  String inches(String v) => '$v polegadas';

  // Camera
  @override
  String get main => 'Principal';
  @override
  String get front => 'Frontal';
  @override
  String back(int n) => 'Traseira $n';
  @override
  String get maxVideo => 'Vídeo máximo';
  @override
  String get raw => 'RAW';
  @override
  String get flash => 'Flash';
  @override
  String get camera2Api => 'API Camera2';
  @override
  String get ois => 'OIS';
  @override
  String get levelLegacy => 'Legado';
  @override
  String get levelLimited => 'Limitado';
  @override
  String get levelFull => 'Completo';
  @override
  String get level3 => 'Nível 3';
  @override
  String get levelExternal => 'Externo';

  // Thermal
  @override
  String get surface => 'Superfície';
  @override
  String zone(String name) => 'Zona $name';
  @override
  String get cpuTemperatureChart => 'Temperatura da CPU';
  @override
  String get thermalStatus => 'Estado térmico';
  @override
  String get throttling => 'Limitação (throttling)';
  @override
  String get monitoredZones => 'Zonas monitoradas';
  @override
  String get active => 'Ativa';
  @override
  String get inactive => 'Inativa';
  @override
  String get thermalNone => 'Normal';
  @override
  String get thermalLight => 'Leve';
  @override
  String get thermalModerate => 'Moderado';
  @override
  String get thermalSevere => 'Severo';
  @override
  String get thermalCritical => 'Crítico';
  @override
  String get thermalEmergency => 'Emergência';
  @override
  String get thermalShutdown => 'Desligamento';

  // Sensors
  @override
  String get accelerometer => 'Acelerômetro';
  @override
  String get gyroscope => 'Giroscópio';
  @override
  String get magnetometer => 'Magnetômetro';
  @override
  String get light => 'Luz';
  @override
  String get proximity => 'Proximidade';
  @override
  String get barometer => 'Barômetro';
  @override
  String get ambientTemperature => 'Temperatura ambiente';
  @override
  String get gravity => 'Gravidade';
  @override
  String get steps => 'Passos';
  @override
  String get totalSensors => 'Total de sensores';

  // System tabs
  @override
  String get tabSystemInfo => 'Sistema';
  @override
  String get tabDevice => 'Aparelho';
  @override
  String get tabNetwork => 'Rede';
  @override
  String get tabWireless => 'Sem fio';
  @override
  String get tabApps => 'Apps';
  @override
  String get tabTests => 'Testes';

  // System
  @override
  String get androidLabel => 'Android';
  @override
  String get apiLevel => 'Nível da API';
  @override
  String get securityPatch => 'Patch de segurança';
  @override
  String get kernel => 'Kernel';
  @override
  String get build => 'Build';
  @override
  String get bootloader => 'Bootloader';
  @override
  String get root => 'Root';
  @override
  String get selinux => 'SELinux';
  @override
  String get playServices => 'Google Play Services';
  @override
  String get webView => 'WebView';
  @override
  String get uptime => 'Tempo ligado';
  @override
  String get locked => 'Bloqueado';
  @override
  String get unlocked => 'Desbloqueado';
  @override
  String get detected => 'Detectado';
  @override
  String get notDetected => 'Não detectado';
  @override
  String get enforcing => 'Obrigatório';
  @override
  String get permissive => 'Permissivo';

  // Device
  @override
  String get model => 'Modelo';
  @override
  String get manufacturer => 'Fabricante';
  @override
  String get codename => 'Codinome';
  @override
  String get board => 'Placa';
  @override
  String get hardware => 'Hardware';
  @override
  String get brand => 'Marca';
  @override
  String get buildType => 'Tipo de build';
  @override
  String get androidId => 'Android ID';
  @override
  String get language => 'Idioma';
  @override
  String get timeZone => 'Fuso horário';

  // Network
  @override
  String get wifi => 'Wi-Fi';
  @override
  String get cellular => 'Rede móvel';
  @override
  String get network => 'Rede';
  @override
  String get signal => 'Sinal';
  @override
  String get linkSpeed => 'Velocidade do link';
  @override
  String get standard => 'Padrão';
  @override
  String get localIp => 'IP local';
  @override
  String get dns => 'DNS';
  @override
  String get carrier => 'Operadora';
  @override
  String get notConnected => 'Sem conexão';
  @override
  String get signalExcellent => 'Excelente';
  @override
  String get signalGood => 'Bom';
  @override
  String get signalFair => 'Razoável';
  @override
  String get signalPoor => 'Fraco';
  @override
  String channelOf(String freq, int channel) => '$freq · canal $channel';

  // Wireless
  @override
  String get bluetooth => 'Bluetooth';
  @override
  String get nfc => 'NFC';
  @override
  String get uwb => 'UWB';
  @override
  String get gnss => 'GNSS';
  @override
  String get usb => 'USB';
  @override
  String get sim => 'SIM';
  @override
  String get wifiDirect => 'Wi-Fi Direct';
  @override
  String get infrared => 'Infravermelho';
  @override
  String get usbHost => 'Host';
  @override
  String get usbAccessory => 'Acessório';
  @override
  String simSlots(int n, bool esim) =>
      esim ? '$n chip + eSIM' : (n == 1 ? '1 chip' : '$n chips');

  // Apps
  @override
  String get appsEmptyTitle => 'Nenhum app';
  @override
  String get appsEmptyMessage => 'Não encontramos apps instalados.';
  @override
  String appSubtitle(String? version, int? target, String? size) => [
    ?(version == null ? null : 'v$version'),
    ?(target == null ? null : 'API alvo $target'),
    ?size,
  ].join(' · ');

  // Permission notices

  @override
  String get locationNoticeTitle => 'Permitir localização';

  @override
  String get locationNoticeBody =>
      'O Android só mostra o nome da rede Wi-Fi a apps com acesso à localização. O Spectra usa esse acesso apenas para ler o nome da rede, no seu aparelho. Nada é enviado para fora do celular.';

  @override
  String get phoneNoticeTitle => 'Permitir acesso ao telefone';

  @override
  String get phoneNoticeBody =>
      'Para mostrar o tipo de rede móvel (2G, 3G, 4G ou 5G), o Android exige a permissão de telefone. O Spectra não lê chamadas, contatos nem o seu número.';

  @override
  String get notificationNoticeTitle => 'Permitir notificações';

  @override
  String get notificationNoticeBody =>
      'O Android mostra uma notificação enquanto o Spectra registra o histórico em segundo plano. Você pode parar a qualquer momento.';

  @override
  String get microphoneNoticeTitle => 'Permitir microfone';

  @override
  String get microphoneNoticeBody =>
      'Para testar o microfone, o Spectra grava 3 segundos e toca de volta. A gravação fica só na memória e não é salva nem enviada.';

  @override
  String get activityNoticeTitle => 'Permitir atividade física';

  @override
  String get activityNoticeBody =>
      'Para mostrar a contagem de passos, o Spectra lê o contador de passos do celular. A contagem fica só no aparelho e não é salva nem enviada.';

  @override
  String get permissionAllow => 'Permitir';

  @override
  String get permissionNotNow => 'Agora não';

  @override
  String get permissionOpenSettings => 'Abrir configurações';

  @override
  String get enableLocation => 'Ativar localização';

  @override
  String get allowLocationForName =>
      'Permitir localização para ver o nome da rede';

  @override
  String get allowPhoneForType =>
      'Permitir acesso ao telefone para ver o tipo de rede';

  @override
  String get enableLocationForName =>
      'Ativar localização para ver o nome da rede';

  @override
  String get openSettingsForLocation =>
      'Abrir configurações para permitir a localização';

  @override
  String get openSettingsForPhone =>
      'Abrir configurações para permitir o acesso ao telefone';

  @override
  String chartCaption(String min, String max, String window) =>
      'mín. $min · máx. $max · $window';
  @override
  String chartSemantics(String title, String value, String caption) =>
      '$title: $value, $caption';
  @override
  String get windowMinute => 'últimos 60 s';
  @override
  String get windowTenMinutes => 'últimos 10 min';
  @override
  String get axisMinute => '−60 s';
  @override
  String get axisTenMinutes => '−10 min';
  @override
  String get axisNow => 'agora';
  @override
  String get collectingData => 'Coletando dados…';

  // Redesigned detail pages
  @override
  String get live => 'AO VIVO';
  @override
  String get searchHardware => 'Buscar hardware';

  @override
  String get noMatches => 'Nada encontrado';

  @override
  String sensorsActive(int n) => '$n ativos';

  @override
  String get motion => 'Movimento';

  @override
  String get tempShort => 'Temp';

  @override
  String get loadAndClock => 'carga % · GHz';

  @override
  String get coresLive => 'Núcleos · ao vivo';
  @override
  String get loadByCluster => 'Carga por cluster';
  @override
  String get clusterPrime => 'Prime';
  @override
  String get clusterPerformance => 'Desempenho';
  @override
  String get clusterEfficiency => 'Eficiência';
  @override
  String clusters(int n) => n == 1 ? '1 cluster' : '$n clusters';
  @override
  String clusterUnit(int n) => n == 1 ? 'cluster' : 'clusters';
  @override
  String get onlineCores => 'Ligados';
  @override
  String onlineOf(int online, int total) => '$online de $total';
  @override
  String get scaling => 'Escala';
  @override
  String get average => 'Média';
  @override
  String get composition => 'Composição';
  @override
  String get zramSwap => 'Swap zRAM';
  @override
  String get graphicsStack => 'Pilha gráfica';
  @override
  String get gpuClock => 'Clock';
  @override
  String minMax(String min, String max) => 'mín. $min · máx. $max';
  @override
  String coresOnline(int online, int total) => '$online de $total online';

  // Redesigned hardware pages
  @override
  String get internal => 'Interno';
  @override
  String timeRemaining(String time) => '≈ $time restantes';
  @override
  String timeToFull(String time) => '≈ $time para carregar';
  @override
  String get charger => 'Carregador';
  @override
  String get pluggedAc => 'Tomada';
  @override
  String get pluggedUsb => 'USB';
  @override
  String get pluggedWireless => 'Sem fio';
  @override
  String get notPlugged => 'Desconectado';
  @override
  String pixels(int n) => '$n px';
  @override
  String get rearCameras => 'traseiras';
  @override
  String frontCameras(int n) => n == 1 ? '+ 1 frontal' : '+ $n frontais';
  @override
  String hardwareLevel(String level) => 'Nível de hardware: $level';
  @override
  String millimeters(String value) => '$value mm';
  @override
  String get sensorsAvailable => 'disponíveis';
  @override
  String get liveReadings => 'Leituras ao vivo';
  @override
  String usedUnit(String unit) => '$unit usados';
  @override
  String get zonesShort => 'Zonas';
  @override
  String get noThrottling => 'sem limitação';
  @override
  String get healthShort => 'Saúde';
  @override
  String get capacityShort => 'Capacidade';
  @override
  String get designShort => 'Projeto';
  @override
  String get dischargeLegend => 'Descarga';
  @override
  String get chargeLegend => 'Carga';
  @override
  String get panel => 'Painel';
  @override
  String get adaptiveBrightness => 'Brilho adaptativo';
  @override
  String get on => 'ON';
  @override
  String get off => 'OFF';
  @override
  String pixelsPerInch(String n) => '$n ppi';
  @override
  String peakNits(String n) => '$n nits de pico';
  @override
  String refreshRange(String low, String high) => '$low–$high Hz';
  @override
  String diagonal(String inches) => '$inches″';
  @override
  String get heatLoad => 'Carga térmica';
  @override
  String heatLoadValue(String percent) => '$percent do limite';
  @override
  String get ultrawide => 'Ultrawide';
  @override
  String get telephoto => 'Teleobjetiva';
  @override
  String camerasCount(int n) => '$n câmeras';
  @override
  String camera2Level(String level) => 'Camera2 $level';
  @override
  String get autofocus => 'Autofoco';
  @override
  String get fixedFocus => 'Foco fixo';
  @override
  String get manualSensor => 'Sensor manual';
  @override
  String get burst => 'Rajada';
  @override
  String get hdrCapture => 'HDR';
  @override
  String degrees(String value) => '$value°';
  @override
  String get andMore => 'e mais';
}
