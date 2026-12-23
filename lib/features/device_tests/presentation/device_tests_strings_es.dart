import '../domain/entities/action_outcomes.dart';
import '../domain/entities/device_test.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/entities/signal_readings.dart';
import '../domain/entities/test_run.dart';
import 'device_tests_strings.dart';

/// [DeviceTestsStrings] in Spanish.
class DeviceTestsStringsEs extends DeviceTestsStrings {
  const DeviceTestsStringsEs();

  static const _months = [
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

  static const _colors = [
    'Rojo',
    'Verde',
    'Azul',
    'Blanco',
    'Negro',
    'Degradado',
  ];

  static String _decimal(double v, [int digits = 1]) =>
      v.toStringAsFixed(digits).replaceFirst('.', ',').replaceFirst('-', '−');

  @override
  String get pageTitle => 'Pruebas';
  @override
  String get testAll => 'Probar todo';
  @override
  String get passed => 'Correcto';
  @override
  String get failed => 'Falló';
  @override
  String get notTested => 'Sin probar';
  @override
  String get unavailable => 'No disponible';
  @override
  String get unavailableDetail => 'No disponible en este dispositivo';
  @override
  String get neverTested => 'Aún sin probar';
  @override
  String get skip => 'Omitir';
  @override
  String get skipTest => 'Omitir prueba';
  @override
  String get retry => 'Repetir';
  @override
  String get nextTest => 'Siguiente prueba';
  @override
  String get finish => 'Terminar';
  @override
  String get resultHeading => 'Resultado de la prueba';
  @override
  String get close => 'Cerrar';
  @override
  String get shortcutTitle => 'Probar el dispositivo';

  @override
  String get shortcutDescription => 'Pantalla, sonido, sensores, botones y más';

  @override
  String shortcutSubtitle(int passed, int available) =>
      '$shortcutDescription · $passed de $available superadas';

  @override
  String get listErrorTitle => 'No se pudieron leer las pruebas';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String name(DeviceTest test) => switch (test) {
    DeviceTest.display => 'Pantalla',
    DeviceTest.touchscreen => 'Pantalla táctil',
    DeviceTest.multitouch => 'Multitoque',
    DeviceTest.loudspeaker => 'Altavoz',
    DeviceTest.earpiece => 'Altavoz de llamada',
    DeviceTest.microphone => 'Micrófono',
    DeviceTest.vibration => 'Vibración',
    DeviceTest.lightSensor => 'Sensor de luz',
    DeviceTest.proximity => 'Proximidad',
    DeviceTest.accelerometer => 'Acelerómetro',
    DeviceTest.charging => 'Carga',
    DeviceTest.bluetooth => 'Bluetooth',
    DeviceTest.flashlight => 'Linterna',
    DeviceTest.fingerprint => 'Huella digital',
    DeviceTest.volumeUp => 'Volumen +',
    DeviceTest.volumeDown => 'Volumen −',
    DeviceTest.haptics => 'Háptica',
    DeviceTest.powerButton => 'Botón de encendido',
    DeviceTest.compass => 'Brújula',
    DeviceTest.gyroscope => 'Giroscopio',
    DeviceTest.rotation => 'Rotación de pantalla',
    DeviceTest.wifi => 'Wi-Fi',
    DeviceTest.gps => 'GPS',
    DeviceTest.sim => 'Señal de la SIM',
    DeviceTest.rearCamera => 'Cámara trasera',
    DeviceTest.frontCamera => 'Cámara frontal',
  };

  @override
  String instruction(DeviceTest test) => switch (test) {
    DeviceTest.display =>
      'Busca píxeles apagados, manchas o colores incorrectos. Toca la pantalla '
          'para cambiar el color.',
    DeviceTest.touchscreen =>
      'Desliza el dedo por todos los cuadros hasta que se pongan verdes.',
    DeviceTest.multitouch => 'Apoya dos o más dedos en el área a la vez.',
    DeviceTest.loudspeaker => 'Sube el volumen y aleja el teléfono del oído.',
    DeviceTest.earpiece => 'Apoya la parte superior del teléfono en la oreja.',
    DeviceTest.microphone => 'Habla cerca del teléfono durante 3 segundos.',
    DeviceTest.vibration => 'Sostén el teléfono en la mano.',
    DeviceTest.lightSensor =>
      'El sensor está cerca de la cámara frontal, en la parte superior de la '
          'pantalla.',
    DeviceTest.proximity =>
      'Cubre la parte superior de la pantalla con la mano y luego aléjala.',
    DeviceTest.accelerometer =>
      'Inclina el teléfono hacia todos los lados y haz rodar la bola.',
    DeviceTest.charging => 'Usa el cargador y el cable del dispositivo.',
    DeviceTest.bluetooth =>
      'Mantén un dispositivo Bluetooth cerca. Debe aparecer en la lista.',
    DeviceTest.flashlight =>
      'Mira la parte trasera del teléfono, cerca de la cámara.',
    DeviceTest.fingerprint => 'Usa un dedo ya registrado en el dispositivo.',
    DeviceTest.volumeUp || DeviceTest.volumeDown =>
      'Pulsa el botón de subir volumen y luego el de bajar volumen.',
    DeviceTest.haptics => 'Toca cada efecto y compara la fuerza de cada uno.',
    DeviceTest.powerButton => 'Pulsa el botón de encendido: la pantalla se apaga y se enciende de nuevo.',
    DeviceTest.compass =>
      'Gira el teléfono. La aguja debe seguir apuntando al norte.',
    DeviceTest.gyroscope => 'Gira el teléfono alrededor de cada eje. Los anillos reaccionan a la velocidad.',
    DeviceTest.rotation =>
      'Pon el teléfono de lado. La pantalla debe acompañarlo.',
    DeviceTest.wifi => 'Comprueba que el teléfono ve redes cercanas y mantiene una señal estable.',
    DeviceTest.gps => 'Acércate a una ventana o sal al aire libre. La prueba se supera cuando se fija la posición.',
    DeviceTest.sim => 'Comprueba el nombre del operador y la intensidad de la señal de cada SIM.',
    DeviceTest.rearCamera => 'Haz una foto y comprueba el enfoque y el color.',
    DeviceTest.frontCamera =>
      'Encuadra tu cara y haz una foto. Comprueba el enfoque y la exposición.',
  };

  @override
  String group(TestGroup group) => switch (group) {
    TestGroup.screen => 'Pantalla y toque',
    TestGroup.sound => 'Audio y vibración',
    TestGroup.buttons => 'Botones',
    TestGroup.sensors => 'Movimiento y sensores',
    TestGroup.connectivity => 'Conectividad',
    TestGroup.camera => 'Cámara y luz',
    TestGroup.security => 'Seguridad y energía',
  };

  @override
  String question(DeviceTest test) => switch (test) {
    DeviceTest.display => '¿Viste algún defecto en la pantalla?',
    DeviceTest.loudspeaker => '¿Oíste el sonido por el altavoz?',
    DeviceTest.earpiece => '¿Oíste el sonido cerca de la oreja?',
    DeviceTest.microphone => '¿Oíste la grabación?',
    DeviceTest.vibration => '¿Sentiste vibrar el teléfono?',
    DeviceTest.flashlight => '¿Se encendió la linterna del teléfono?',
    DeviceTest.haptics => '¿Notaste la diferencia entre los efectos?',
    DeviceTest.compass => '¿La aguja apunta al norte?',
    DeviceTest.gyroscope => '¿Reaccionaron los anillos al giro?',
    DeviceTest.wifi => '¿El teléfono encontró las redes correctas?',
    DeviceTest.bluetooth => '¿El teléfono encontró los dispositivos Bluetooth?',
    DeviceTest.gps => '¿Se fijó la posición?',
    DeviceTest.sim => '¿La SIM muestra el operador y la señal?',
    DeviceTest.rearCamera => '¿La foto salió nítida y con el color correcto?',
    DeviceTest.frontCamera => '¿La foto salió nítida y bien expuesta?',
    _ => '',
  };

  @override
  String runDate(DateTime at, DateTime now) {
    final time = DeviceTestsStrings.clock(at);
    return switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'Hoy, $time',
      1 => 'Ayer, $time',
      _ => '${at.day} ${_months[at.month - 1]}, $time',
    };
  }

  @override
  String lastDate(DateTime at, DateTime now) {
    final time = DeviceTestsStrings.clock(at);
    return switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'hoy, $time',
      1 => 'ayer, $time',
      _ => '${at.day} ${_months[at.month - 1]}, $time',
    };
  }

  @override
  String summaryLine({
    required int passed,
    required int available,
    required int failed,
    DateTime? last,
    required DateTime now,
  }) {
    final head = '$passed de $available superadas';
    final middle = failed > 0
        ? ' · $failed ${failed == 1 ? 'falló' : 'fallaron'}'
        : '';
    final tail = last == null ? '' : ' · última prueba ${lastDate(last, now)}';
    return '$head$middle$tail';
  }

  @override
  String resultTitle(DeviceTest test, TestResult result) =>
      '${name(test)} ${result == TestResult.passed ? 'superó la prueba' : 'falló'}';

  @override
  String resultBody(DeviceTest test, TestResult result) {
    if (test == DeviceTest.display && result == TestResult.passed) {
      return 'Confirmaste que la pantalla no tiene píxeles apagados, manchas '
          'ni colores incorrectos.';
    }
    if (test == DeviceTest.microphone && result == TestResult.failed) {
      return 'No se captó ningún sonido en los 3 segundos. Comprueba que nada '
          'cubra el micrófono e inténtalo de nuevo.';
    }
    return result == TestResult.passed
        ? 'Todo en orden en esta prueba.'
        : 'Algo no funcionó como se esperaba. Revisa e inténtalo de nuevo.';
  }

  @override
  String testedChip(DateTime at, DateTime now, int tested, int available) {
    final time = DeviceTestsStrings.clock(at);
    final when = switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'hoy a las $time',
      1 => 'ayer a las $time',
      _ => 'el ${at.day} ${_months[at.month - 1]} a las $time',
    };
    return 'Probado $when · $tested de $available';
  }

  @override
  String displayColorCaption(int index, int total) =>
      '${_colors[index]} · ${index + 1} de $total';

  @override
  String get displayIdle => 'Revisa los colores de la pantalla';

  @override
  String get displayStart => 'Iniciar prueba de color';

  @override
  String touchProgress(int touched, int total) =>
      '$touched de $total zonas tocadas';

  @override
  String touches(int count) => count == 1 ? '1 toque' : '$count toques';

  @override
  String multitouchLimits(int min, int? max) => max == null
      ? 'Mínimo $min'
      : 'Mínimo $min · este dispositivo admite hasta $max';

  @override
  String get tonePlaying => 'Reproduciendo un tono de 1 kHz';
  @override
  String mediaVolume(int percent) => 'Volumen multimedia al $percent %';
  @override
  String get earpiecePlaying => 'Reproduciendo en el altavoz de llamada';
  @override
  String get headphonesNotice =>
      'Desconecta los auriculares para hacer esta prueba';
  @override
  String get earpieceNote => 'El sonido es bajo, como en una llamada';

  @override
  String recording(int seconds) =>
      'Grabando… 0:0$seconds de 0:0${DeviceTestsStrings.recordSeconds}';

  @override
  String micLevel(int percent, {required bool aboveMinimum}) =>
      'Nivel $percent % · ${aboveMinimum ? 'por encima' : 'por debajo'} del '
      'mínimo';

  @override
  String get micAfterNote => 'Después Spectra reproduce la grabación';
  @override
  String get micPlayback => 'Reproduciendo la grabación…';
  @override
  String get micDeniedTitle => 'Sin acceso al micrófono';
  @override
  String get micAllow => 'Permitir micrófono';
  @override
  String get micPermissionTitle => 'Permitir micrófono';
  @override
  String get micPermissionBody =>
      'Para probar el micrófono, Spectra graba 3 segundos y los reproduce. '
      'La grabación queda solo en la memoria y no se guarda ni se envía.';
  @override
  String get micPermissionAllow => 'Permitir';
  @override
  String get micPermissionNotNow => 'Ahora no';

  @override
  String get lightUnit => 'lx';
  @override
  String get lightLive => 'En vivo · sensor de luz ambiental';
  @override
  String lightBaseline(int lux) => 'Lectura inicial: $lux lx';
  @override
  String get lightCover => 'Cubre el sensor con la mano';
  @override
  String get lightUncover => 'Descubre el sensor';
  @override
  String get lightNeedMoreLight => 'Ve a un lugar con más luz';

  @override
  String get proximityFar => 'Lejos';
  @override
  String get proximityNear => 'Cerca';
  @override
  String get proximityFarDetected => 'Lejos detectado';
  @override
  String get proximityNearDetected => 'Cerca detectado';
  @override
  String get proximityMoveAway => 'Aleja la mano otra vez';

  @override
  String accelValue(double value) => '${_decimal(value)} m/s²';
  @override
  String get accelOk => '✓ ok';
  @override
  String get accelMoveMore => 'mueve más';
  @override
  String ballSemantics(double x, double y) =>
      'Inclinación x ${_decimal(x)}, y ${_decimal(y)}';

  @override
  String get chargingNow => 'Cargando';
  @override
  String get notCharging => 'Sin cargador';
  @override
  String chargingValues(double amps, double volts, int percent) =>
      '${_decimal(amps)} A · ${_decimal(volts, 0)} V · $percent %';
  @override
  String get chargingPlug => 'Conecta el cargador';
  @override
  String get chargingUnplug => 'Desconecta el cargador';

  @override
  String get vibrating => 'Vibrando…';
  @override
  String get vibrationPattern => 'Patrón: corto · largo · corto';
  @override
  String get vibrateAgain => 'Vibrar de nuevo';

  @override
  String get torchOn => 'Linterna encendida';
  @override
  String get torchOff => 'Linterna apagada';
  @override
  String get torchHint => 'Toca el botón para apagar y encender de nuevo';

  @override
  String get bluetoothOff => 'Bluetooth apagado';
  @override
  String get bluetoothOn => 'Bluetooth encendido';
  @override
  String get bluetoothOffBody =>
      'Activa el Bluetooth para buscar dispositivos cercanos.';
  @override
  String get bluetoothEnable => 'Activar';
  @override
  String get bluetoothScanning => 'Buscando dispositivos…';
  @override
  String get bluetoothNone => 'Ningún dispositivo encontrado';
  @override
  String get bluetoothFailed => 'No se pudo escanear. Activa el Bluetooth.';
  @override
  String get bluetoothResults => 'Resultados';
  @override
  String get bluetoothNearby => 'Cerca';
  @override
  String get bluetoothScanAgain => 'Escanear de nuevo';
  @override
  String get nearbyPermissionTitle => 'Permitir dispositivos cercanos';
  @override
  String get nearbyPermissionBody =>
      'Android exige el permiso de dispositivos cercanos (ubicación en versiones antiguas) para buscar dispositivos Bluetooth. Spectra solo lista lo que hay alrededor y no guarda ni envía nada.';
  @override
  String bluetoothFound(int count) => count == 1
      ? '1 dispositivo encontrado'
      : '$count dispositivos encontrados';
  @override
  String bluetoothScanningCount(int count) =>
      'Buscando… ${count == 1 ? '1 dispositivo' : '$count dispositivos'}';
  @override
  String bluetoothKind(BluetoothKind kind) => switch (kind) {
    BluetoothKind.audio => 'Audio',
    BluetoothKind.speaker => 'Altavoz',
    BluetoothKind.wearable => 'Vestible',
    BluetoothKind.phone => 'Teléfono',
    BluetoothKind.computer => 'Ordenador',
    BluetoothKind.peripheral => 'Periférico',
    BluetoothKind.health => 'Salud',
    BluetoothKind.lowEnergy => 'Bluetooth LE',
    BluetoothKind.other => 'Dispositivo',
  };

  @override
  String get fingerprintPromptTitle => 'Spectra';
  @override
  String get fingerprintPromptSubtitle => 'Confirma tu identidad';
  @override
  String get fingerprintPromptDescription => 'Toca el sensor de huella digital';
  @override
  String get fingerprintPromptCancel => 'Cancelar';
  @override
  String get fingerprintNote =>
      'Ventana de Android · Spectra solo recibe si funcionó o no';
  @override
  String get fingerprintNoneEnrolled => 'Ninguna huella registrada';
  @override
  String get fingerprintUnavailable =>
      'Este dispositivo no puede usar la huella ahora';
  @override
  String get fingerprintRetry => 'Intentar de nuevo';

  @override
  String get volumeTitle => 'Volumen';
  @override
  String get volumeUpLabel => 'Volumen +';
  @override
  String get volumeDownLabel => 'Volumen −';
  @override
  String get volumeDetected => 'Detectado ✓';
  @override
  String get volumePressNow => 'Pulsa ahora';
  @override
  String get volumeNote => 'El volumen no cambia durante la prueba';

  @override
  String get testsOverline => 'Pruebas interactivas';
  @override
  String get testPill => 'Probar';
  @override
  String summaryHeadline(int passed, int available) =>
      '$passed de $available superadas';
  @override
  String? summaryDetail({
    required int failed,
    DateTime? last,
    required DateTime now,
  }) {
    final parts = [
      if (failed > 0) '$failed ${failed == 1 ? 'falló' : 'fallaron'}',
      if (last != null) 'última prueba ${lastDate(last, now)}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  @override
  String get shortcutOverline => 'Pruebas de hardware';

  @override
  String get torchTurnOn => 'Encender';
  @override
  String get torchTurnOff => 'Apagar';
  @override
  String get toneIdle => 'Reproduce el tono de prueba';
  @override
  String get tonePlay => 'Reproducir tono';
  @override
  String get toneStop => 'Detener';
  @override
  String get vibrationIdle => 'Siente la vibración';
  @override
  String get vibrate => 'Vibrar';
  @override
  String get vibrationLength => '1 s';
  @override
  String get micIdle => 'Graba y escucha';
  @override
  String get micRecord => 'Grabar';
  @override
  String get micDone => 'Grabación reproducida';
  @override
  String get lightDark => 'Oscuro';
  @override
  String get lightBright => 'Claro';
  @override
  String get lightScaleMax => '10.000+';
  @override
  String get lightDone => 'Sensor de luz funciona';
  @override
  String get proximityCover => 'Cubre el sensor';
  @override
  String get proximityDone => 'Sensor de proximidad funciona';
  @override
  String get accelTilt => 'Inclina el teléfono';
  @override
  String get accelDone => 'Todos los ejes se movieron';
  @override
  String get axesTitle => 'Ejes';
  @override
  String get chargerConnected => 'Cable conectado';
  @override
  String get chargerRemoved => 'Cable retirado';
  @override
  String get chargingDone => 'Cargador detectado';
  @override
  String get fingerprintIdle => 'Toca el sensor';
  @override
  String get fingerprintScanning => 'Esperando la huella…';
  @override
  String get fingerprintRecognized => 'Huella reconocida';
  @override
  String get fingerprintRejected => 'Huella no reconocida';
  @override
  String get fingerprintScan => 'Leer huella';
  @override
  String get volumePress => 'Pulsa los botones de volumen';
  @override
  String get volumeWaiting => 'Esperando…';

  // ---- Permissions of the signal tests ---------------------------------

  @override
  String get permissionNeededTitle => 'Permiso necesario';
  @override
  String get permissionAllow => 'Permitir';
  @override
  String get permissionNotNow => 'Ahora no';
  @override
  String get permissionOpenSettings => 'Abrir ajustes';
  @override
  String get locationPermissionTitle => 'Permitir ubicación';
  @override
  String get locationPermissionBody =>
      'Android exige el permiso de ubicación para listar redes Wi-Fi y leer '
      'el GPS. Spectra no guarda ni envía tu posición.';
  @override
  String get phonePermissionTitle => 'Permitir teléfono';
  @override
  String get phonePermissionBody =>
      'Android exige el permiso de teléfono para leer la señal y el '
      'operador de la SIM. Spectra no lee llamadas ni contactos.';
  @override
  String get permissionBlockedBody =>
      'Se rechazó el permiso. Abre los ajustes de la app para permitirlo.';

  // ---- Wi-Fi ------------------------------------------------------------

  @override
  String get wifiScanning => 'Buscando redes…';
  @override
  String get wifiNone => 'No se encontró ninguna red';
  @override
  String get wifiFailed => 'No se pudo escanear. Activa el Wi-Fi.';
  @override
  String wifiFound(int count) =>
      count == 1 ? '1 red encontrada' : '$count redes encontradas';
  @override
  String wifiConnectedTo(String ssid) => '$ssid · conectada';
  @override
  String get wifiResults => 'Resultados';
  @override
  String get wifiScanAgain => 'Escanear de nuevo';
  @override
  String get wifiConnected => 'Conectada';
  @override
  String get wifiSeen => 'Vista';
  @override
  String get wifiSecured => 'Protegida';
  @override
  String get wifiOpenNetwork => 'Abierta';
  @override
  String get wifiHidden => 'Red oculta';

  // ---- GPS --------------------------------------------------------------

  @override
  String get gpsSearching => 'Buscando satélites…';
  @override
  String get gpsFailed => 'No se pudo leer el GPS. Activa la ubicación.';
  @override
  String gpsSatellites(int count) =>
      count == 1 ? '1 satélite' : '$count satélites';
  @override
  String gpsFixed(int count) => 'Posición fijada · ${gpsSatellites(count)}';
  @override
  String get gpsFixedNoCount => 'Posición fijada';
  @override
  String gpsSatellitesUsed(int used) => '$used en uso';
  @override
  String get gpsRestart => 'Reiniciar búsqueda';

  // ---- SIM --------------------------------------------------------------

  @override
  String get simWaiting => 'Leyendo la señal de la SIM…';
  @override
  String get simNone => 'No se encontró ninguna SIM';
  @override
  String get simNoSignal => 'Sin señal';
  @override
  String get simCards => 'Tarjetas SIM';
  @override
  String simSlot(int slot) => 'SIM $slot';
  @override
  String get simRoaming => 'Roaming';
  @override
  String get simOn => 'Activado';
  @override
  String get simOff => 'Desactivado';
  @override
  String get simEsim => 'eSIM';
  @override
  String get simFailed => 'No se pudo leer la señal de la SIM.';

  // ---- Compass ----------------------------------------------------------

  @override
  String get compassNorth => 'N';
  @override
  String get compassEast => 'E';
  @override
  String get compassSouth => 'S';
  @override
  String get compassWest => 'O';
  @override
  String get compassWaiting => 'Buscando el campo magnético…';
  @override
  String compassHeading(String cardinal, int degrees) =>
      'Rumbo $cardinal · $degrees°';
  @override
  String compassAccuracy(CompassAccuracy accuracy) => switch (accuracy) {
    CompassAccuracy.high => 'Precisión: alta',
    CompassAccuracy.medium => 'Precisión: media',
    CompassAccuracy.low => 'Precisión: baja',
  };

  // ---- Gyroscope ----------------------------------------------------------

  @override
  String get gyroIdle => 'Gira el teléfono';
  @override
  String get gyroDone => 'Giro detectado';
  @override
  String gyroValue(double value) => '${_decimal(value, 2)} rad/s';

  // ---- Screen rotation ----------------------------------------------------

  @override
  String get rotationPortrait => 'Vertical';
  @override
  String get rotationLandscape => 'Horizontal';
  @override
  String get rotationReverse => 'Vertical invertido';
  @override
  String get rotationTurn => 'Gira a horizontal';
  @override
  String get rotationDone => 'Vertical y horizontal detectados';

  // ---- Power button -------------------------------------------------------

  @override
  String get powerPress => 'Pulsa el botón de encendido';
  @override
  String get powerWake => 'Enciende la pantalla de nuevo';
  @override
  String get powerDone => 'Botón de encendido funcionando';
  @override
  String get powerScreenOff => 'Pantalla apagada';
  @override
  String get powerScreenOn => 'Pantalla encendida';

  // ---- Cameras ------------------------------------------------------------

  @override
  String get cameraOpen => 'Abrir la cámara';
  @override
  String get cameraTake => 'Hacer foto';
  @override
  String get cameraAgain => 'Hacer otra foto';
  @override
  String get cameraOpening => 'Abriendo la cámara…';
  @override
  String get cameraRearReady => 'Cámara trasera lista';
  @override
  String get cameraFrontReady => 'Cámara frontal lista';
  @override
  String get cameraTaken => 'Foto hecha';
  @override
  String get cameraCancelled => 'Ninguna foto hecha';

  // ---- Haptics ------------------------------------------------------------

  @override
  String hapticLabel(HapticEffect effect) => switch (effect) {
    HapticEffect.tick => 'Toque',
    HapticEffect.light => 'Suave',
    HapticEffect.medium => 'Medio',
    HapticEffect.strong => 'Fuerte',
    HapticEffect.doubleTick => 'Doble',
  };
  @override
  String get hapticsIdle => 'Siente cada intensidad';
  @override
  String hapticsPlayed(HapticEffect effect) => hapticLabel(effect);
  @override
  String get hapticsPlay => 'Reproducir efecto';
  @override
  String get hapticsFailed => 'Este teléfono no vibra con varias intensidades';

  @override
  String ghz(double value) {
    final text = value == value.roundToDouble()
        ? value.round().toString()
        : value.toString();
    return '${text.replaceAll('.', ',')} GHz';
  }
}
