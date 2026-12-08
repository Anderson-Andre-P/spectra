/// User-facing copy of the device feature (pt-BR).
abstract final class DeviceStrings {
  // Shared
  static const unavailable = '—';
  static const yes = 'Sim';
  static const no = 'Não';
  static const supported = 'Compatível';
  static const notSupported = 'Não compatível';
  static const enabled = 'Ativado';
  static const disabled = 'Desativado';
  static const retry = 'Tentar de novo';
  static const errorTitle = 'Não foi possível ler';
  static const noReading = 'Sem leitura';

  // Tabs
  static const tabHome = 'Início';
  static const tabHardware = 'Hardware';
  static const tabSensors = 'Sensores';
  static const tabSystem = 'Sistema';

  // Home
  static const appName = 'Spectra';
  static const yourDevice = 'Seu aparelho';
  static String ram(String size) => '$size de RAM';
  static String api(int level) => 'API $level';
  static String android(String version) => 'Android $version';
  static String cores(int n) => n == 1 ? '1 núcleo' : '$n núcleos';
  static String homeSubtitle(String model, String android, String? uptime) =>
      uptime == null
      ? '$model · $android'
      : '$model · $android · ligado há $uptime';
  static const cpu = 'CPU';
  static const gpu = 'GPU';
  static const ramLabel = 'RAM';
  static const battery = 'Bateria';
  static const temperature = 'Temperatura';
  static const storage = 'Armazenamento';
  static String ofTotal(String total) => 'de $total';

  // Hardware list
  static const hardwareTitle = 'Hardware';
  static const memory = 'Memória';
  static const display = 'Tela';
  static const camera = 'Câmera';
  static const thermal = 'Térmico';

  // Detail titles
  static const cpuCores = 'Núcleos da CPU';
  static const sensors = 'Sensores';
  static const systemTitle = 'Sistema';

  // CPU
  static const chipset = 'Chipset';
  static const architecture = 'Arquitetura';
  static const coresLabel = 'Núcleos';
  static const governor = 'Governor';
  static const frequency = 'Frequência';
  static const abis = 'ABIs';
  static const cpuUsageChart = 'Uso da CPU · 60 s';
  static const perCoreFrequency = 'Frequência por núcleo';
  static String seeAllCores(int n) => 'Ver os $n núcleos ao vivo';
  static const bit64 = '64 bits';
  static const bit32 = '32 bits';
  static String coreName(int index, String? model) =>
      model == null ? 'Núcleo $index' : 'Núcleo $index · $model';
  static const coreOffline = 'Desligado';

  // GPU
  static const usage = 'Uso';
  static const renderer = 'Renderizador';
  static const vendor = 'Fabricante';
  static const openGl = 'OpenGL ES';
  static const vulkan = 'Vulkan';
  static const glExtensions = 'Extensões GL';
  static const gpuUsageChart = 'Uso da GPU · 60 s';
  static String maxFrequency(String value) => 'máx. $value';

  // Memory
  static const swap = 'Swap';
  static const totalRam = 'RAM total';
  static const inUse = 'Em uso';
  static const cached = 'Em cache';
  static const available = 'Disponível';
  static const perAppLimit = 'Limite por app';
  static const type = 'Tipo';
  static const speed = 'Velocidade';
  static const jvmHeap = 'Heap da JVM';

  // Storage
  static const used = 'Usado';
  static const free = 'Livre';
  static String percentAvailable(String percent) => '$percent disponível';
  static const fileSystem = 'Sistema de arquivos';
  static const encryption = 'Criptografia';
  static const sdCard = 'Cartão SD';
  static const notAvailable = 'Indisponível';

  // Battery
  static const level = 'Nível';
  static const health = 'Saúde';
  static const voltage = 'Tensão';
  static const current = 'Corrente';
  static const power = 'Potência';
  static const currentCapacity = 'Capacidade atual';
  static const designCapacity = 'Capacidade de projeto';
  static const technology = 'Tecnologia';
  static const cycles = 'Ciclos';
  static const charging = 'Carregando';
  static const discharging = 'Descarregando';
  static const full = 'Cheia';
  static const notCharging = 'Sem carregar';
  static const unknown = 'Desconhecido';
  static String healthValue(String state, String? percent) =>
      percent == null ? state : '$state · $percent';
  static const healthGood = 'Boa';
  static const healthOverheat = 'Superaquecida';
  static const healthDead = 'Inutilizada';
  static const healthOverVoltage = 'Sobretensão';
  static const healthFailure = 'Falha';
  static const healthCold = 'Fria';

  // Display
  static const resolution = 'Resolução';
  static const density = 'Densidade';
  static const refreshRate = 'Taxa de atualização';
  static const hdr = 'HDR';
  static const size = 'Tamanho';
  static const aspectRatio = 'Proporção';
  static const colorGamut = 'Gama de cores';
  static const wideGamut = 'Ampla (Display P3)';
  static const standardGamut = 'Padrão (sRGB)';
  static const brightness = 'Brilho';
  static const screenTimeout = 'Tempo de tela';
  static const noHdr = 'Sem HDR';
  static String inches(String v) => '$v polegadas';

  // Camera
  static const main = 'Principal';
  static const front = 'Frontal';
  static String back(int n) => 'Traseira $n';
  static const maxVideo = 'Vídeo máximo';
  static const raw = 'RAW';
  static const flash = 'Flash';
  static const camera2Api = 'API Camera2';
  static const ois = 'OIS';
  static const levelLegacy = 'Legado';
  static const levelLimited = 'Limitado';
  static const levelFull = 'Completo';
  static const level3 = 'Nível 3';
  static const levelExternal = 'Externo';

  // Thermal
  static const surface = 'Superfície';
  static String zone(String name) => 'Zona $name';
  static const cpuTemperatureChart = 'Temperatura da CPU · 10 min';
  static const thermalStatus = 'Estado térmico';
  static const throttling = 'Limitação (throttling)';
  static const monitoredZones = 'Zonas monitoradas';
  static const active = 'Ativa';
  static const inactive = 'Inativa';
  static const thermalNone = 'Normal';
  static const thermalLight = 'Leve';
  static const thermalModerate = 'Moderado';
  static const thermalSevere = 'Severo';
  static const thermalCritical = 'Crítico';
  static const thermalEmergency = 'Emergência';
  static const thermalShutdown = 'Desligamento';

  // Sensors
  static const accelerometer = 'Acelerômetro';
  static const gyroscope = 'Giroscópio';
  static const magnetometer = 'Magnetômetro';
  static const light = 'Luz';
  static const proximity = 'Proximidade';
  static const barometer = 'Barômetro';
  static const ambientTemperature = 'Temperatura ambiente';
  static const gravity = 'Gravidade';
  static const steps = 'Passos';
  static const totalSensors = 'Total de sensores';

  // System tabs
  static const tabSystemInfo = 'Sistema';
  static const tabDevice = 'Aparelho';
  static const tabNetwork = 'Rede';
  static const tabWireless = 'Sem fio';
  static const tabApps = 'Apps';
  static const tabTests = 'Testes';

  // System
  static const androidLabel = 'Android';
  static const apiLevel = 'Nível da API';
  static const securityPatch = 'Patch de segurança';
  static const kernel = 'Kernel';
  static const build = 'Build';
  static const bootloader = 'Bootloader';
  static const root = 'Root';
  static const selinux = 'SELinux';
  static const playServices = 'Google Play Services';
  static const webView = 'WebView';
  static const uptime = 'Tempo ligado';
  static const locked = 'Bloqueado';
  static const unlocked = 'Desbloqueado';
  static const detected = 'Detectado';
  static const notDetected = 'Não detectado';
  static const enforcing = 'Obrigatório';
  static const permissive = 'Permissivo';

  // Device
  static const model = 'Modelo';
  static const manufacturer = 'Fabricante';
  static const codename = 'Codinome';
  static const board = 'Placa';
  static const hardware = 'Hardware';
  static const brand = 'Marca';
  static const buildType = 'Tipo de build';
  static const androidId = 'Android ID';
  static const language = 'Idioma';
  static const timeZone = 'Fuso horário';

  // Network
  static const wifi = 'Wi-Fi';
  static const cellular = 'Rede móvel';
  static const network = 'Rede';
  static const signal = 'Sinal';
  static const linkSpeed = 'Velocidade do link';
  static const standard = 'Padrão';
  static const localIp = 'IP local';
  static const dns = 'DNS';
  static const carrier = 'Operadora';
  static const notConnected = 'Sem conexão';
  static const signalExcellent = 'Excelente';
  static const signalGood = 'Bom';
  static const signalFair = 'Razoável';
  static const signalPoor = 'Fraco';
  static String channelOf(String freq, int channel) => '$freq · canal $channel';

  // Wireless
  static const bluetooth = 'Bluetooth';
  static const nfc = 'NFC';
  static const uwb = 'UWB';
  static const gnss = 'GNSS';
  static const usb = 'USB';
  static const sim = 'SIM';
  static const wifiDirect = 'Wi-Fi Direct';
  static const infrared = 'Infravermelho';
  static const usbHost = 'Host';
  static const usbAccessory = 'Acessório';
  static String simSlots(int n, bool esim) =>
      esim ? '$n chip + eSIM' : (n == 1 ? '1 chip' : '$n chips');

  // Apps
  static const appsEmptyTitle = 'Nenhum app';
  static const appsEmptyMessage = 'Não encontramos apps instalados.';
  static String appSubtitle(String? version, int? target, String? size) => [
    ?(version == null ? null : 'v$version'),
    ?(target == null ? null : 'API alvo $target'),
    ?size,
  ].join(' · ');

  // Tests
  static const testDisplay = 'Tela';
  static const testMultitouch = 'Multitoque';
  static const testFlashlight = 'Lanterna';
  static const testLoudspeaker = 'Alto-falante';
  static const testMicrophone = 'Microfone';
  static const testProximity = 'Proximidade';
  static const testLightSensor = 'Sensor de luz';
  static const testVibration = 'Vibração';
  static const testFingerprint = 'Impressão digital';
  static const testVolumeButtons = 'Botões de volume';
  static const passed = 'Presente';
  static const missing = 'Ausente';
  static const notTested = 'Não testado';
  static String points(int n) => '$n pontos';
}
