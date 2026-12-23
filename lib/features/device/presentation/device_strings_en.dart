import 'device_strings.dart';

/// [DeviceStrings] in American English.
final class DeviceStringsEn extends DeviceStrings {
  const DeviceStringsEn();

  // Shared
  @override
  String get yes => 'Yes';
  @override
  String get no => 'No';
  @override
  String get supported => 'Supported';
  @override
  String get notSupported => 'Not supported';
  @override
  String get enabled => 'Enabled';
  @override
  String get disabled => 'Disabled';
  @override
  String get retry => 'Try again';
  @override
  String get errorTitle => 'Couldn\'t read';
  @override
  String get noReading => 'No reading';

  // Home
  @override
  String get settings => 'Settings';

  @override
  String get yourDevice => 'Your device';
  @override
  String ram(String size) => '$size RAM';
  @override
  String api(int level) => 'API $level';
  @override
  String android(String version) => 'Android $version';
  @override
  String cores(int n) => n == 1 ? '1 core' : '$n cores';
  @override
  String homeSubtitle(String model, String android, String? uptime) =>
      uptime == null ? '$model · $android' : '$model · $android · up $uptime';
  @override
  String get cpu => 'CPU';
  @override
  String get gpu => 'GPU';
  @override
  String get ramLabel => 'RAM';
  @override
  String get battery => 'Battery';
  @override
  String get temperature => 'Temperature';
  @override
  String get storage => 'Storage';
  @override
  String ofTotal(String total) => 'of $total';

  // Hardware list
  @override
  String get hardwareTitle => 'Hardware';
  @override
  String get memory => 'Memory';
  @override
  String get display => 'Display';
  @override
  String get camera => 'Camera';
  @override
  String get thermal => 'Thermal';

  // Detail titles
  @override
  String get cpuCores => 'Cores';
  @override
  String get sensors => 'Sensors';
  @override
  String get systemTitle => 'System';

  // CPU
  @override
  String get chipset => 'Chipset';
  @override
  String get architecture => 'Architecture';
  @override
  String get coresLabel => 'Cores';
  @override
  String get governor => 'Governor';
  @override
  String get frequency => 'Frequency';
  @override
  String get abis => 'ABIs';
  @override
  String get cpuUsageChart => 'CPU usage';
  @override
  String get cpuLoadChart => 'CPU load';
  @override
  String get cpuOwn => 'App CPU';
  @override
  String get cpuOwnChart => 'CPU use of this app';
  @override
  String get cpuOwnCaption => 'only this app, not the whole phone';
  @override
  String get perCoreFrequency => 'Frequency per core';
  @override
  String seeAllCores(int n) => 'See all $n cores live';
  @override
  String get bit64 => '64-bit';
  @override
  String get bit32 => '32-bit';
  @override
  String coreName(int index, String? model) =>
      model == null ? 'Core $index' : 'Core $index · $model';
  @override
  String get coreOffline => 'Offline';

  // GPU
  @override
  String get usage => 'Usage';
  @override
  String get renderer => 'Renderer';
  @override
  String get vendor => 'Vendor';
  @override
  String get openGl => 'OpenGL ES';
  @override
  String get vulkan => 'Vulkan';
  @override
  String get glExtensions => 'GL extensions';
  @override
  String get gpuUsageChart => 'GPU usage';
  @override
  String maxFrequency(String value) => 'max $value';

  // Memory
  @override
  String get swap => 'Swap';
  @override
  String get totalRam => 'Total RAM';
  @override
  String get inUse => 'In use';
  @override
  String get cached => 'Cached';
  @override
  String get available => 'Available';
  @override
  String get perAppLimit => 'Per-app limit';
  @override
  String get type => 'Type';
  @override
  String get speed => 'Speed';
  @override
  String get jvmHeap => 'JVM heap';

  // Storage
  @override
  String get used => 'Used';
  @override
  String get free => 'Free';
  @override
  String percentAvailable(String percent) => '$percent available';
  @override
  String get fileSystem => 'File system';
  @override
  String get encryption => 'Encryption';
  @override
  String get sdCard => 'SD card';
  @override
  String get notAvailable => 'Not available';

  // Battery
  @override
  String get level => 'Level';
  @override
  String get health => 'Battery health';
  @override
  String get voltage => 'Voltage';
  @override
  String get current => 'Current';
  @override
  String get power => 'Power';
  @override
  String get currentCapacity => 'Current capacity';
  @override
  String get designCapacity => 'Design capacity';
  @override
  String get technology => 'Technology';
  @override
  String get cycles => 'Cycles';
  @override
  String get charging => 'Charging';
  @override
  String get discharging => 'Discharging';
  @override
  String get full => 'Full';
  @override
  String get notCharging => 'Not charging';
  @override
  String get unknown => 'Unknown';
  @override
  String healthValue(String state, String? percent) =>
      percent == null ? state : '$state · $percent';
  @override
  String get healthGood => 'Good';
  @override
  String get healthOverheat => 'Overheated';
  @override
  String get healthDead => 'Dead';
  @override
  String get healthOverVoltage => 'Over voltage';
  @override
  String get healthFailure => 'Failure';
  @override
  String get healthCold => 'Cold';

  // Display
  @override
  String get resolution => 'Resolution';
  @override
  String get density => 'Density';
  @override
  String get refreshRate => 'Refresh rate';
  @override
  String get hdr => 'HDR';
  @override
  String get size => 'Size';
  @override
  String get aspectRatio => 'Aspect ratio';
  @override
  String get colorGamut => 'Color gamut';
  @override
  String get wideGamut => 'Wide (Display P3)';
  @override
  String get standardGamut => 'Standard (sRGB)';
  @override
  String get brightness => 'Brightness';
  @override
  String get screenTimeout => 'Screen timeout';
  @override
  String get noHdr => 'No HDR';
  @override
  String inches(String v) => '$v inches';

  // Camera
  @override
  String get main => 'Main';
  @override
  String get front => 'Front';
  @override
  String back(int n) => 'Rear $n';
  @override
  String get maxVideo => 'Max video';
  @override
  String get raw => 'RAW';
  @override
  String get flash => 'Flash';
  @override
  String get camera2Api => 'Camera2 API';
  @override
  String get ois => 'OIS';
  @override
  String get levelLegacy => 'Legacy';
  @override
  String get levelLimited => 'Limited';
  @override
  String get levelFull => 'Full';
  @override
  String get level3 => 'Level 3';
  @override
  String get levelExternal => 'External';

  // Thermal
  @override
  String get surface => 'Surface';
  @override
  String zone(String name) => 'Zone $name';
  @override
  String get cpuTemperatureChart => 'CPU temperature';
  @override
  String get thermalStatus => 'Thermal status';
  @override
  String get throttling => 'Throttling';
  @override
  String get monitoredZones => 'Monitored zones';
  @override
  String get active => 'Active';
  @override
  String get inactive => 'Inactive';
  @override
  String get thermalNone => 'Normal';
  @override
  String get thermalLight => 'Light';
  @override
  String get thermalModerate => 'Moderate';
  @override
  String get thermalSevere => 'Severe';
  @override
  String get thermalCritical => 'Critical';
  @override
  String get thermalEmergency => 'Emergency';
  @override
  String get thermalShutdown => 'Shutdown';

  // Sensors
  @override
  String get accelerometer => 'Accelerometer';
  @override
  String get gyroscope => 'Gyroscope';
  @override
  String get magnetometer => 'Magnetometer';
  @override
  String get light => 'Light';
  @override
  String get proximity => 'Proximity';
  @override
  String get barometer => 'Barometer';
  @override
  String get ambientTemperature => 'Ambient temperature';
  @override
  String get gravity => 'Gravity';
  @override
  String get steps => 'Steps';
  @override
  String get totalSensors => 'Total sensors';

  // System tabs
  @override
  String get tabSystemInfo => 'System';
  @override
  String get tabDevice => 'Device';
  @override
  String get tabNetwork => 'Network';
  @override
  String get tabWireless => 'Wireless';
  @override
  String get tabApps => 'Apps';
  @override
  String get tabTests => 'Tests';

  // System
  @override
  String get androidLabel => 'Android';
  @override
  String get apiLevel => 'API level';
  @override
  String get securityPatch => 'Security patch';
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
  String get uptime => 'Uptime';
  @override
  String get locked => 'Locked';
  @override
  String get unlocked => 'Unlocked';
  @override
  String get detected => 'Detected';
  @override
  String get notDetected => 'Not detected';
  @override
  String get enforcing => 'Enforcing';
  @override
  String get permissive => 'Permissive';

  // Device
  @override
  String get model => 'Model';
  @override
  String get manufacturer => 'Manufacturer';
  @override
  String get codename => 'Codename';
  @override
  String get board => 'Board';
  @override
  String get hardware => 'Hardware';
  @override
  String get brand => 'Brand';
  @override
  String get buildType => 'Build type';
  @override
  String get androidId => 'Android ID';
  @override
  String get language => 'Language';
  @override
  String get timeZone => 'Time zone';

  // Network
  @override
  String get wifi => 'Wi-Fi';
  @override
  String get cellular => 'Cellular';
  @override
  String get network => 'Network';
  @override
  String get signal => 'Signal';
  @override
  String get linkSpeed => 'Link speed';
  @override
  String get standard => 'Standard';
  @override
  String get localIp => 'Local IP';
  @override
  String get dns => 'DNS';
  @override
  String get carrier => 'Carrier';
  @override
  String get notConnected => 'Not connected';
  @override
  String get signalExcellent => 'Excellent';
  @override
  String get signalGood => 'Good';
  @override
  String get signalFair => 'Fair';
  @override
  String get signalPoor => 'Poor';
  @override
  String channelOf(String freq, int channel) => '$freq · channel $channel';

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
  String get infrared => 'Infrared';
  @override
  String get usbHost => 'Host';
  @override
  String get usbAccessory => 'Accessory';
  @override
  String simSlots(int n, bool esim) =>
      esim ? '$n SIM + eSIM' : (n == 1 ? '1 SIM' : '$n SIMs');

  // Apps
  @override
  String get appsEmptyTitle => 'No apps';
  @override
  String get appsEmptyMessage => 'We couldn\'t find any installed apps.';
  @override
  String appSubtitle(String? version, int? target, String? size) => [
    ?(version == null ? null : 'v$version'),
    ?(target == null ? null : 'Target API $target'),
    ?size,
  ].join(' · ');

  // Permission notices

  @override
  String get locationNoticeTitle => 'Allow location access';

  @override
  String get locationNoticeBody =>
      'Android only shows the Wi-Fi network name to apps with location access. Spectra uses that access only to read the network name, on your device. Nothing leaves your phone.';

  @override
  String get phoneNoticeTitle => 'Allow phone access';

  @override
  String get phoneNoticeBody =>
      'To show the mobile network type (2G, 3G, 4G or 5G), Android requires the phone permission. Spectra does not read calls, contacts or your number.';

  @override
  String get notificationNoticeTitle => 'Allow notifications';

  @override
  String get notificationNoticeBody =>
      'Android shows a notification while Spectra records the history in the background. You can stop at any time.';

  @override
  String get microphoneNoticeTitle => 'Allow microphone';

  @override
  String get microphoneNoticeBody =>
      'To test the microphone, Spectra records 3 seconds and plays it back. The recording stays in memory only and is never saved or sent.';

  @override
  String get activityNoticeTitle => 'Allow physical activity';

  @override
  String get activityNoticeBody =>
      'To show your step count, Spectra reads the step counter of the phone. The count stays on the phone and is never saved or sent.';

  @override
  String get permissionAllow => 'Allow';

  @override
  String get permissionNotNow => 'Not now';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get enableLocation => 'Turn on location';

  @override
  String get allowLocationForName => 'Allow location to see the network name';

  @override
  String get allowPhoneForType => 'Allow phone access to see the network type';

  @override
  String get enableLocationForName =>
      'Turn on location to see the network name';

  @override
  String get openSettingsForLocation => 'Open settings to allow location';

  @override
  String get openSettingsForPhone => 'Open settings to allow phone access';

  @override
  String chartCaption(String min, String max, String window) =>
      'min. $min · max. $max · $window';
  @override
  String chartSemantics(String title, String value, String caption) =>
      '$title: $value, $caption';
  @override
  String get windowMinute => 'last 60 s';
  @override
  String get windowTenMinutes => 'last 10 min';
  @override
  String get axisMinute => '−60 s';
  @override
  String get axisTenMinutes => '−10 min';
  @override
  String get axisNow => 'now';
  @override
  String get collectingData => 'Collecting data…';

  // Redesigned detail pages
  @override
  String get live => 'LIVE';
  @override
  String get searchHardware => 'Search hardware';

  @override
  String get noMatches => 'Nothing matches';

  @override
  String sensorsActive(int n) => '$n active';

  @override
  String get motion => 'Motion';

  @override
  String get tempShort => 'Temp';

  @override
  String get loadAndClock => 'load % · GHz';

  @override
  String get coresLive => 'Cores · live';
  @override
  String get loadByCluster => 'Load by cluster';
  @override
  String get clusterPrime => 'Prime';
  @override
  String get clusterPerformance => 'Performance';
  @override
  String get clusterEfficiency => 'Efficiency';
  @override
  String clusters(int n) => n == 1 ? '1 cluster' : '$n clusters';
  @override
  String clusterUnit(int n) => n == 1 ? 'cluster' : 'clusters';
  @override
  String get onlineCores => 'Online';
  @override
  String onlineOf(int online, int total) => '$online of $total';
  @override
  String get scaling => 'Scaling';
  @override
  String get average => 'Average';
  @override
  String get composition => 'Composition';
  @override
  String get zramSwap => 'zRAM swap';
  @override
  String get graphicsStack => 'Graphics stack';
  @override
  String get gpuClock => 'Clock';
  @override
  String minMax(String min, String max) => 'min. $min · max. $max';
  @override
  String coresOnline(int online, int total) => '$online of $total online';

  // Redesigned hardware pages
  @override
  String get internal => 'Internal';
  @override
  String timeRemaining(String time) => '≈ $time left';
  @override
  String timeToFull(String time) => '≈ $time to full';
  @override
  String get charger => 'Charger';
  @override
  String get pluggedAc => 'Wall outlet';
  @override
  String get pluggedUsb => 'USB';
  @override
  String get pluggedWireless => 'Wireless';
  @override
  String get notPlugged => 'Not plugged';
  @override
  String pixels(int n) => '$n px';
  @override
  String get rearCameras => 'rear';
  @override
  String frontCameras(int n) => '+ $n front';
  @override
  String hardwareLevel(String level) => 'Hardware level: $level';
  @override
  String millimeters(String value) => '$value mm';
  @override
  String get sensorsAvailable => 'available';
  @override
  String get liveReadings => 'Live readings';
  @override
  String usedUnit(String unit) => '$unit used';
  @override
  String get zonesShort => 'Zones';
  @override
  String get noThrottling => 'no throttling';
  @override
  String get healthShort => 'Health';
  @override
  String get capacityShort => 'Capacity';
  @override
  String get designShort => 'Design';
  @override
  String get dischargeLegend => 'Discharge';
  @override
  String get chargeLegend => 'Charge';
  @override
  String get panel => 'Panel';
  @override
  String get adaptiveBrightness => 'Adaptive brightness';
  @override
  String get on => 'ON';
  @override
  String get off => 'OFF';
  @override
  String pixelsPerInch(String n) => '$n ppi';
  @override
  String peakNits(String n) => '$n nits peak';
  @override
  String refreshRange(String low, String high) => '$low–$high Hz';
  @override
  String diagonal(String inches) => '$inches″';
  @override
  String get heatLoad => 'Heat load';
  @override
  String heatLoadValue(String percent) => '$percent of the limit';
  @override
  String get ultrawide => 'Ultrawide';
  @override
  String get telephoto => 'Telephoto';
  @override
  String camerasCount(int n) => '$n cameras';
  @override
  String camera2Level(String level) => 'Camera2 $level';
  @override
  String get autofocus => 'Autofocus';
  @override
  String get fixedFocus => 'Fixed focus';
  @override
  String get manualSensor => 'Manual sensor';
  @override
  String get burst => 'Burst';
  @override
  String get hdrCapture => 'HDR';
  @override
  String degrees(String value) => '$value°';
  @override
  String get andMore => 'and more';
}
