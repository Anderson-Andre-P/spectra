import 'device_strings.dart';

/// [DeviceStrings] in Spanish.
final class DeviceStringsEs extends DeviceStrings {
  const DeviceStringsEs();

  // Shared
  @override
  String get yes => 'Sí';
  @override
  String get no => 'No';
  @override
  String get supported => 'Compatible';
  @override
  String get notSupported => 'No compatible';
  @override
  String get enabled => 'Activado';
  @override
  String get disabled => 'Desactivado';
  @override
  String get retry => 'Reintentar';
  @override
  String get errorTitle => 'No se pudo leer';
  @override
  String get noReading => 'Sin lectura';

  // Home
  @override
  String get settings => 'Configuración';

  @override
  String get yourDevice => 'Tu dispositivo';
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
      : '$model · $android · encendido hace $uptime';
  @override
  String get cpu => 'CPU';
  @override
  String get gpu => 'GPU';
  @override
  String get ramLabel => 'RAM';
  @override
  String get battery => 'Batería';
  @override
  String get temperature => 'Temperatura';
  @override
  String get storage => 'Almacenamiento';
  @override
  String ofTotal(String total) => 'de $total';

  // Hardware list
  @override
  String get hardwareTitle => 'Hardware';
  @override
  String get memory => 'Memoria';
  @override
  String get display => 'Pantalla';
  @override
  String get camera => 'Cámara';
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
  String get architecture => 'Arquitectura';
  @override
  String get coresLabel => 'Núcleos';
  @override
  String get governor => 'Governor';
  @override
  String get frequency => 'Frecuencia';
  @override
  String get abis => 'ABIs';
  @override
  String get cpuUsageChart => 'Uso de la CPU';
  @override
  String get cpuLoadChart => 'Carga de la CPU';
  @override
  String get cpuOwn => 'CPU de la app';
  @override
  String get cpuOwnChart => 'Uso de CPU de esta app';
  @override
  String get cpuOwnCaption => 'solo esta app, no todo el teléfono';
  @override
  String get perCoreFrequency => 'Frecuencia por núcleo';
  @override
  String seeAllCores(int n) => 'Ver los $n núcleos en vivo';
  @override
  String get bit64 => '64 bits';
  @override
  String get bit32 => '32 bits';
  @override
  String coreName(int index, String? model) =>
      model == null ? 'Núcleo $index' : 'Núcleo $index · $model';
  @override
  String get coreOffline => 'Apagado';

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
  String get glExtensions => 'Extensiones GL';
  @override
  String get gpuUsageChart => 'Uso de la GPU';
  @override
  String maxFrequency(String value) => 'máx. $value';

  // Memory
  @override
  String get swap => 'Swap';
  @override
  String get totalRam => 'RAM total';
  @override
  String get inUse => 'En uso';
  @override
  String get cached => 'En caché';
  @override
  String get available => 'Disponible';
  @override
  String get perAppLimit => 'Límite por app';
  @override
  String get type => 'Tipo';
  @override
  String get speed => 'Velocidad';
  @override
  String get jvmHeap => 'Heap de la JVM';

  // Storage
  @override
  String get used => 'Usado';
  @override
  String get free => 'Libre';
  @override
  String percentAvailable(String percent) => '$percent disponible';
  @override
  String get fileSystem => 'Sistema de archivos';
  @override
  String get encryption => 'Cifrado';
  @override
  String get sdCard => 'Tarjeta SD';
  @override
  String get notAvailable => 'No disponible';

  // Battery
  @override
  String get level => 'Nivel';
  @override
  String get health => 'Salud de la batería';
  @override
  String get voltage => 'Voltaje';
  @override
  String get current => 'Corriente';
  @override
  String get power => 'Potencia';
  @override
  String get currentCapacity => 'Capacidad actual';
  @override
  String get designCapacity => 'Capacidad de diseño';
  @override
  String get technology => 'Tecnología';
  @override
  String get cycles => 'Ciclos';
  @override
  String get charging => 'Cargando';
  @override
  String get discharging => 'Descargando';
  @override
  String get full => 'Completa';
  @override
  String get notCharging => 'Sin cargar';
  @override
  String get unknown => 'Desconocido';
  @override
  String healthValue(String state, String? percent) =>
      percent == null ? state : '$state · $percent';
  @override
  String get healthGood => 'Buena';
  @override
  String get healthOverheat => 'Sobrecalentada';
  @override
  String get healthDead => 'Inutilizada';
  @override
  String get healthOverVoltage => 'Sobrevoltaje';
  @override
  String get healthFailure => 'Falla';
  @override
  String get healthCold => 'Fría';

  // Display
  @override
  String get resolution => 'Resolución';
  @override
  String get density => 'Densidad';
  @override
  String get refreshRate => 'Frecuencia de actualización';
  @override
  String get hdr => 'HDR';
  @override
  String get size => 'Tamaño';
  @override
  String get aspectRatio => 'Relación de aspecto';
  @override
  String get colorGamut => 'Gama de colores';
  @override
  String get wideGamut => 'Amplia (Display P3)';
  @override
  String get standardGamut => 'Estándar (sRGB)';
  @override
  String get brightness => 'Brillo';
  @override
  String get screenTimeout => 'Tiempo de pantalla';
  @override
  String get noHdr => 'Sin HDR';
  @override
  String inches(String v) => '$v pulgadas';

  // Camera
  @override
  String get main => 'Principal';
  @override
  String get front => 'Frontal';
  @override
  String back(int n) => 'Trasera $n';
  @override
  String get maxVideo => 'Video máximo';
  @override
  String get raw => 'RAW';
  @override
  String get flash => 'Flash';
  @override
  String get camera2Api => 'API Camera2';
  @override
  String get ois => 'OIS';
  @override
  String get levelLegacy => 'Heredado';
  @override
  String get levelLimited => 'Limitado';
  @override
  String get levelFull => 'Completo';
  @override
  String get level3 => 'Nivel 3';
  @override
  String get levelExternal => 'Externo';

  // Thermal
  @override
  String get surface => 'Superficie';
  @override
  String zone(String name) => 'Zona $name';
  @override
  String get cpuTemperatureChart => 'Temperatura de la CPU';
  @override
  String get thermalStatus => 'Estado térmico';
  @override
  String get throttling => 'Limitación (throttling)';
  @override
  String get monitoredZones => 'Zonas monitoreadas';
  @override
  String get active => 'Activa';
  @override
  String get inactive => 'Inactiva';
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
  String get thermalEmergency => 'Emergencia';
  @override
  String get thermalShutdown => 'Apagado';

  // Sensors
  @override
  String get accelerometer => 'Acelerómetro';
  @override
  String get gyroscope => 'Giroscopio';
  @override
  String get magnetometer => 'Magnetómetro';
  @override
  String get light => 'Luz';
  @override
  String get proximity => 'Proximidad';
  @override
  String get barometer => 'Barómetro';
  @override
  String get ambientTemperature => 'Temperatura ambiente';
  @override
  String get gravity => 'Gravedad';
  @override
  String get steps => 'Pasos';
  @override
  String get totalSensors => 'Total de sensores';

  // System tabs
  @override
  String get tabSystemInfo => 'Sistema';
  @override
  String get tabDevice => 'Dispositivo';
  @override
  String get tabNetwork => 'Red';
  @override
  String get tabWireless => 'Inalámbrico';
  @override
  String get tabApps => 'Apps';
  @override
  String get tabTests => 'Pruebas';

  // System
  @override
  String get androidLabel => 'Android';
  @override
  String get apiLevel => 'Nivel de API';
  @override
  String get securityPatch => 'Parche de seguridad';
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
  String get uptime => 'Tiempo encendido';
  @override
  String get locked => 'Bloqueado';
  @override
  String get unlocked => 'Desbloqueado';
  @override
  String get detected => 'Detectado';
  @override
  String get notDetected => 'No detectado';
  @override
  String get enforcing => 'Obligatorio';
  @override
  String get permissive => 'Permisivo';

  // Device
  @override
  String get model => 'Modelo';
  @override
  String get manufacturer => 'Fabricante';
  @override
  String get codename => 'Nombre en clave';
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
  String get timeZone => 'Zona horaria';

  // Network
  @override
  String get wifi => 'Wi-Fi';
  @override
  String get cellular => 'Red móvil';
  @override
  String get network => 'Red';
  @override
  String get signal => 'Señal';
  @override
  String get linkSpeed => 'Velocidad del enlace';
  @override
  String get standard => 'Estándar';
  @override
  String get localIp => 'IP local';
  @override
  String get dns => 'DNS';
  @override
  String get carrier => 'Operador';
  @override
  String get notConnected => 'Sin conexión';
  @override
  String get signalExcellent => 'Excelente';
  @override
  String get signalGood => 'Buena';
  @override
  String get signalFair => 'Regular';
  @override
  String get signalPoor => 'Débil';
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
  String get infrared => 'Infrarrojo';
  @override
  String get usbHost => 'Host';
  @override
  String get usbAccessory => 'Accesorio';
  @override
  String simSlots(int n, bool esim) =>
      esim ? '$n SIM + eSIM' : (n == 1 ? '1 SIM' : '$n SIM');

  // Apps
  @override
  String get appsEmptyTitle => 'Ninguna app';
  @override
  String get appsEmptyMessage => 'No encontramos apps instaladas.';
  @override
  String appSubtitle(String? version, int? target, String? size) => [
    ?(version == null ? null : 'v$version'),
    ?(target == null ? null : 'API objetivo $target'),
    ?size,
  ].join(' · ');

  // Permission notices

  @override
  String get locationNoticeTitle => 'Permitir ubicación';

  @override
  String get locationNoticeBody =>
      'Android solo muestra el nombre de la red Wi-Fi a las apps con acceso a la ubicación. Spectra usa ese acceso únicamente para leer el nombre de la red, en tu dispositivo. Nada sale de tu teléfono.';

  @override
  String get phoneNoticeTitle => 'Permitir acceso al teléfono';

  @override
  String get phoneNoticeBody =>
      'Para mostrar el tipo de red móvil (2G, 3G, 4G o 5G), Android exige el permiso de teléfono. Spectra no lee llamadas, contactos ni tu número.';

  @override
  String get notificationNoticeTitle => 'Permitir notificaciones';

  @override
  String get notificationNoticeBody =>
      'Android muestra una notificación mientras Spectra registra el historial en segundo plano. Puedes detenerlo en cualquier momento.';

  @override
  String get microphoneNoticeTitle => 'Permitir micrófono';

  @override
  String get microphoneNoticeBody =>
      'Para probar el micrófono, Spectra graba 3 segundos y lo reproduce. La grabación queda solo en la memoria y no se guarda ni se envía.';

  @override
  String get activityNoticeTitle => 'Permitir actividad física';

  @override
  String get activityNoticeBody =>
      'Para mostrar el conteo de pasos, Spectra lee el contador de pasos del teléfono. El conteo queda solo en el dispositivo y no se guarda ni se envía.';

  @override
  String get permissionAllow => 'Permitir';

  @override
  String get permissionNotNow => 'Ahora no';

  @override
  String get permissionOpenSettings => 'Abrir configuración';

  @override
  String get enableLocation => 'Activar ubicación';

  @override
  String get allowLocationForName =>
      'Permitir ubicación para ver el nombre de la red';

  @override
  String get allowPhoneForType =>
      'Permitir acceso al teléfono para ver el tipo de red';

  @override
  String get enableLocationForName =>
      'Activar ubicación para ver el nombre de la red';

  @override
  String get openSettingsForLocation =>
      'Abrir configuración para permitir la ubicación';

  @override
  String get openSettingsForPhone =>
      'Abrir configuración para permitir el acceso al teléfono';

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
  String get axisNow => 'ahora';
  @override
  String get collectingData => 'Recopilando datos…';

  // Redesigned detail pages
  @override
  String get live => 'EN VIVO';
  @override
  String get searchHardware => 'Buscar hardware';

  @override
  String get noMatches => 'Nada coincide';

  @override
  String sensorsActive(int n) => '$n activos';

  @override
  String get motion => 'Movimiento';

  @override
  String get tempShort => 'Temp';

  @override
  String get loadAndClock => 'carga % · GHz';

  @override
  String get coresLive => 'Núcleos · en vivo';
  @override
  String get loadByCluster => 'Carga por clúster';
  @override
  String get clusterPrime => 'Prime';
  @override
  String get clusterPerformance => 'Rendimiento';
  @override
  String get clusterEfficiency => 'Eficiencia';
  @override
  String clusters(int n) => n == 1 ? '1 clúster' : '$n clústeres';
  @override
  String clusterUnit(int n) => n == 1 ? 'clúster' : 'clústeres';
  @override
  String get onlineCores => 'Activos';
  @override
  String onlineOf(int online, int total) => '$online de $total';
  @override
  String get scaling => 'Escalado';
  @override
  String get average => 'Promedio';
  @override
  String get composition => 'Composición';
  @override
  String get zramSwap => 'Swap zRAM';
  @override
  String get graphicsStack => 'Pila gráfica';
  @override
  String get gpuClock => 'Reloj';
  @override
  String minMax(String min, String max) => 'mín. $min · máx. $max';
  @override
  String coresOnline(int online, int total) => '$online de $total en línea';

  // Redesigned hardware pages
  @override
  String get internal => 'Interno';
  @override
  String timeRemaining(String time) => '≈ $time restantes';
  @override
  String timeToFull(String time) => '≈ $time para cargar';
  @override
  String get charger => 'Cargador';
  @override
  String get pluggedAc => 'Enchufe';
  @override
  String get pluggedUsb => 'USB';
  @override
  String get pluggedWireless => 'Inalámbrico';
  @override
  String get notPlugged => 'Desconectado';
  @override
  String pixels(int n) => '$n px';
  @override
  String get rearCameras => 'traseras';
  @override
  String frontCameras(int n) => n == 1 ? '+ 1 frontal' : '+ $n frontales';
  @override
  String hardwareLevel(String level) => 'Nivel de hardware: $level';
  @override
  String millimeters(String value) => '$value mm';
  @override
  String get sensorsAvailable => 'disponibles';
  @override
  String get liveReadings => 'Lecturas en vivo';
  @override
  String usedUnit(String unit) => '$unit usados';
  @override
  String get zonesShort => 'Zonas';
  @override
  String get noThrottling => 'sin limitación';
  @override
  String get healthShort => 'Salud';
  @override
  String get capacityShort => 'Capacidad';
  @override
  String get designShort => 'Diseño';
  @override
  String get dischargeLegend => 'Descarga';
  @override
  String get chargeLegend => 'Carga';
  @override
  String get panel => 'Panel';
  @override
  String get adaptiveBrightness => 'Brillo adaptativo';
  @override
  String get on => 'ON';
  @override
  String get off => 'OFF';
  @override
  String pixelsPerInch(String n) => '$n ppp';
  @override
  String peakNits(String n) => '$n nits de pico';
  @override
  String refreshRange(String low, String high) => '$low–$high Hz';
  @override
  String diagonal(String inches) => '$inches″';
  @override
  String get heatLoad => 'Carga térmica';
  @override
  String heatLoadValue(String percent) => '$percent del límite';
  @override
  String get ultrawide => 'Ultra gran angular';
  @override
  String get telephoto => 'Teleobjetivo';
  @override
  String camerasCount(int n) => '$n cámaras';
  @override
  String camera2Level(String level) => 'Camera2 $level';
  @override
  String get autofocus => 'Autoenfoque';
  @override
  String get fixedFocus => 'Foco fijo';
  @override
  String get manualSensor => 'Sensor manual';
  @override
  String get burst => 'Ráfaga';
  @override
  String get hdrCapture => 'HDR';
  @override
  String degrees(String value) => '$value°';
  @override
  String get andMore => 'y más';
}
