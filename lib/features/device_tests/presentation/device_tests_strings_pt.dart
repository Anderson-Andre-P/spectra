import '../domain/entities/action_outcomes.dart';
import '../domain/entities/device_test.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/entities/signal_readings.dart';
import '../domain/entities/test_run.dart';
import 'device_tests_strings.dart';

/// [DeviceTestsStrings] in Brazilian Portuguese (the design's copy).
class DeviceTestsStringsPt extends DeviceTestsStrings {
  const DeviceTestsStringsPt();

  static const _months = [
    'jan.',
    'fev.',
    'mar.',
    'abr.',
    'mai.',
    'jun.',
    'jul.',
    'ago.',
    'set.',
    'out.',
    'nov.',
    'dez.',
  ];

  static const _colors = [
    'Vermelho',
    'Verde',
    'Azul',
    'Branco',
    'Preto',
    'Gradiente',
  ];

  static String _decimal(double v, [int digits = 1]) =>
      v.toStringAsFixed(digits).replaceFirst('.', ',').replaceFirst('-', '−');

  @override
  String get pageTitle => 'Testes';
  @override
  String get testAll => 'Testar tudo';
  @override
  String get passed => 'Passou';
  @override
  String get failed => 'Falhou';
  @override
  String get notTested => 'Não testado';
  @override
  String get unavailable => 'Indisponível';
  @override
  String get unavailableDetail => 'Não disponível neste aparelho';
  @override
  String get neverTested => 'Ainda não testado';
  @override
  String get skip => 'Pular';
  @override
  String get skipTest => 'Pular teste';
  @override
  String get retry => 'Repetir';
  @override
  String get nextTest => 'Próximo teste';
  @override
  String get finish => 'Concluir';
  @override
  String get resultHeading => 'Resultado do teste';
  @override
  String get close => 'Fechar';
  @override
  String get shortcutTitle => 'Testar o aparelho';

  @override
  String get shortcutDescription => 'Tela, som, sensores, botões e mais';

  @override
  String shortcutSubtitle(int passed, int available) =>
      '$shortcutDescription · $passed de $available passaram';

  @override
  String get listErrorTitle => 'Não foi possível ler os testes';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String name(DeviceTest test) => switch (test) {
    DeviceTest.display => 'Tela',
    DeviceTest.touchscreen => 'Touchscreen',
    DeviceTest.multitouch => 'Multitoque',
    DeviceTest.loudspeaker => 'Alto-falante',
    DeviceTest.earpiece => 'Alto-falante de ligação',
    DeviceTest.microphone => 'Microfone',
    DeviceTest.vibration => 'Vibração',
    DeviceTest.lightSensor => 'Sensor de luz',
    DeviceTest.proximity => 'Proximidade',
    DeviceTest.accelerometer => 'Acelerômetro',
    DeviceTest.charging => 'Carregamento',
    DeviceTest.bluetooth => 'Bluetooth',
    DeviceTest.flashlight => 'Lanterna',
    DeviceTest.fingerprint => 'Digital',
    DeviceTest.volumeUp => 'Volume +',
    DeviceTest.volumeDown => 'Volume −',
    DeviceTest.haptics => 'Háptica',
    DeviceTest.powerButton => 'Botão de energia',
    DeviceTest.compass => 'Bússola',
    DeviceTest.gyroscope => 'Giroscópio',
    DeviceTest.rotation => 'Rotação da tela',
    DeviceTest.wifi => 'Wi-Fi',
    DeviceTest.gps => 'GPS',
    DeviceTest.sim => 'Sinal do chip',
    DeviceTest.rearCamera => 'Câmera traseira',
    DeviceTest.frontCamera => 'Câmera frontal',
  };

  @override
  String instruction(DeviceTest test) => switch (test) {
    DeviceTest.display =>
      'Procure pontos apagados, manchas ou cores erradas. Toque na tela para '
          'trocar a cor.',
    DeviceTest.touchscreen =>
      'Passe o dedo por todos os quadrados até que fiquem verdes.',
    DeviceTest.multitouch =>
      'Encoste dois ou mais dedos na área ao mesmo tempo.',
    DeviceTest.loudspeaker => 'Aumente o volume e afaste o celular do ouvido.',
    DeviceTest.earpiece => 'Encoste a parte de cima do celular na orelha.',
    DeviceTest.microphone => 'Fale algo perto do celular durante 3 segundos.',
    DeviceTest.vibration => 'Segure o celular na mão.',
    DeviceTest.lightSensor =>
      'O sensor fica perto da câmera frontal, no alto da tela.',
    DeviceTest.proximity =>
      'Cubra a parte de cima da tela com a mão e depois afaste.',
    DeviceTest.accelerometer =>
      'Incline o celular para todos os lados e role a bola.',
    DeviceTest.charging => 'Use o carregador e o cabo do aparelho.',
    DeviceTest.bluetooth =>
      'Mantenha um aparelho Bluetooth por perto. Ele deve aparecer na lista.',
    DeviceTest.flashlight =>
      'Olhe para a parte de trás do celular, perto da câmera.',
    DeviceTest.fingerprint => 'Use um dedo já cadastrado no aparelho.',
    DeviceTest.volumeUp || DeviceTest.volumeDown =>
      'Aperte o botão de aumentar e depois o de diminuir volume.',
    DeviceTest.haptics => 'Toque em cada efeito e compare a força de cada um.',
    DeviceTest.powerButton =>
      'Aperte o botão de energia: a tela apaga e acende de novo.',
    DeviceTest.compass =>
      'Gire o celular. A agulha deve continuar apontando para o norte.',
    DeviceTest.gyroscope =>
      'Gire o celular em torno de cada eixo. Os anéis reagem à velocidade.',
    DeviceTest.rotation => 'Vire o celular de lado. A tela deve acompanhar.',
    DeviceTest.wifi =>
      'Confira se o celular enxerga redes por perto e mantém um sinal estável.',
    DeviceTest.gps => 'Vá para perto de uma janela ou ao ar livre. O teste passa quando a posição é fixada.',
    DeviceTest.sim =>
      'Confira o nome da operadora e a força do sinal de cada chip.',
    DeviceTest.rearCamera => 'Tire uma foto e confira o foco e a cor.',
    DeviceTest.frontCamera =>
      'Enquadre seu rosto e tire uma foto. Confira o foco e a exposição.',
  };

  @override
  String group(TestGroup group) => switch (group) {
    TestGroup.screen => 'Tela e toque',
    TestGroup.sound => 'Som e vibração',
    TestGroup.buttons => 'Botões',
    TestGroup.sensors => 'Movimento e sensores',
    TestGroup.connectivity => 'Conectividade',
    TestGroup.camera => 'Câmera e luz',
    TestGroup.security => 'Segurança e energia',
  };

  @override
  String question(DeviceTest test) => switch (test) {
    DeviceTest.display => 'Viu algum defeito na tela?',
    DeviceTest.loudspeaker => 'Ouviu o som pelo alto-falante?',
    DeviceTest.earpiece => 'Ouviu o som perto da orelha?',
    DeviceTest.microphone => 'Ouviu a gravação?',
    DeviceTest.vibration => 'Sentiu o celular vibrar?',
    DeviceTest.flashlight => 'A lanterna do celular acendeu?',
    DeviceTest.haptics => 'Sentiu a diferença entre os efeitos?',
    DeviceTest.compass => 'A agulha aponta para o norte?',
    DeviceTest.gyroscope => 'Os anéis reagiram ao giro?',
    DeviceTest.wifi => 'O celular encontrou as redes certas?',
    DeviceTest.bluetooth => 'O celular encontrou os aparelhos Bluetooth?',
    DeviceTest.gps => 'A posição foi fixada?',
    DeviceTest.sim => 'O chip mostra a operadora e o sinal?',
    DeviceTest.rearCamera => 'A foto saiu nítida e com a cor certa?',
    DeviceTest.frontCamera => 'A foto saiu nítida e bem exposta?',
    _ => '',
  };

  @override
  String runDate(DateTime at, DateTime now) {
    final time = DeviceTestsStrings.clock(at);
    return switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'Hoje, $time',
      1 => 'Ontem, $time',
      _ => '${at.day} de ${_months[at.month - 1]}, $time',
    };
  }

  @override
  String lastDate(DateTime at, DateTime now) {
    final time = DeviceTestsStrings.clock(at);
    return switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'hoje, $time',
      1 => 'ontem, $time',
      _ => '${at.day} de ${_months[at.month - 1]}, $time',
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
    final head = '$passed de $available passaram';
    final middle = failed > 0
        ? ' · $failed ${failed == 1 ? 'falhou' : 'falharam'}'
        : '';
    final tail = last == null ? '' : ' · último teste ${lastDate(last, now)}';
    return '$head$middle$tail';
  }

  @override
  String resultTitle(DeviceTest test, TestResult result) =>
      '${name(test)} ${result == TestResult.passed ? 'passou' : 'falhou'}';

  @override
  String resultBody(DeviceTest test, TestResult result) {
    if (test == DeviceTest.display && result == TestResult.passed) {
      return 'Você confirmou que a tela não tem pontos apagados, manchas nem '
          'cores erradas.';
    }
    if (test == DeviceTest.microphone && result == TestResult.failed) {
      return 'Nenhum som foi captado nos 3 segundos. Confira se nada cobre o '
          'microfone e tente de novo.';
    }
    return result == TestResult.passed
        ? 'Tudo certo neste teste.'
        : 'Algo não funcionou como esperado. Confira e tente de novo.';
  }

  @override
  String testedChip(DateTime at, DateTime now, int tested, int available) {
    final time = DeviceTestsStrings.clock(at);
    final when = switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'hoje às $time',
      1 => 'ontem às $time',
      _ => 'em ${at.day} de ${_months[at.month - 1]} às $time',
    };
    return 'Testado $when · $tested de $available';
  }

  @override
  String displayColorCaption(int index, int total) =>
      '${_colors[index]} · ${index + 1} de $total';

  @override
  String get displayIdle => 'Verifique as cores da tela';

  @override
  String get displayStart => 'Iniciar teste de cor';

  @override
  String touchProgress(int touched, int total) =>
      '$touched de $total áreas tocadas';

  @override
  String touches(int count) => count == 1 ? '1 toque' : '$count toques';

  @override
  String multitouchLimits(int min, int? max) => max == null
      ? 'Mínimo $min'
      : 'Mínimo $min · este aparelho aceita até $max';

  @override
  String get tonePlaying => 'Tocando tom de 1 kHz';
  @override
  String mediaVolume(int percent) => 'Volume de mídia em $percent %';
  @override
  String get earpiecePlaying => 'Tocando no alto-falante de ligação';
  @override
  String get headphonesNotice =>
      'Remova o fone de ouvido para fazer este teste';
  @override
  String get earpieceNote => 'O som é baixo, como em uma ligação';

  @override
  String recording(int seconds) =>
      'Gravando… 0:0$seconds de 0:0${DeviceTestsStrings.recordSeconds}';

  @override
  String micLevel(int percent, {required bool aboveMinimum}) =>
      'Nível $percent % · ${aboveMinimum ? 'acima' : 'abaixo'} do mínimo';

  @override
  String get micAfterNote => 'Depois o Spectra toca a gravação de volta';
  @override
  String get micPlayback => 'Tocando a gravação…';
  @override
  String get micDeniedTitle => 'Sem acesso ao microfone';
  @override
  String get micAllow => 'Permitir microfone';
  @override
  String get micPermissionTitle => 'Permitir microfone';
  @override
  String get micPermissionBody =>
      'Para testar o microfone, o Spectra grava 3 segundos e toca de volta. '
      'A gravação fica só na memória e não é salva nem enviada.';
  @override
  String get micPermissionAllow => 'Permitir';
  @override
  String get micPermissionNotNow => 'Agora não';

  @override
  String get lightUnit => 'lx';
  @override
  String get lightLive => 'Ao vivo · sensor de luz ambiente';
  @override
  String lightBaseline(int lux) => 'Leitura inicial: $lux lx';
  @override
  String get lightCover => 'Cubra o sensor com a mão';
  @override
  String get lightUncover => 'Descubra o sensor';
  @override
  String get lightNeedMoreLight => 'Vá para um lugar com mais luz';

  @override
  String get proximityFar => 'Longe';
  @override
  String get proximityNear => 'Perto';
  @override
  String get proximityFarDetected => 'Longe detectado';
  @override
  String get proximityNearDetected => 'Perto detectado';
  @override
  String get proximityMoveAway => 'Afaste a mão de novo';

  @override
  String accelValue(double value) => '${_decimal(value)} m/s²';
  @override
  String get accelOk => '✓ ok';
  @override
  String get accelMoveMore => 'mova mais';
  @override
  String ballSemantics(double x, double y) =>
      'Inclinação x ${_decimal(x)}, y ${_decimal(y)}';

  @override
  String get chargingNow => 'Carregando';
  @override
  String get notCharging => 'Sem carregador';
  @override
  String chargingValues(double amps, double volts, int percent) =>
      '${_decimal(amps)} A · ${_decimal(volts, 0)} V · $percent %';
  @override
  String get chargingPlug => 'Conecte o carregador';
  @override
  String get chargingUnplug => 'Desconecte o carregador';

  @override
  String get vibrating => 'Vibrando…';
  @override
  String get vibrationPattern => 'Padrão: curto · longo · curto';
  @override
  String get vibrateAgain => 'Vibrar de novo';

  @override
  String get torchOn => 'Lanterna ligada';
  @override
  String get torchOff => 'Lanterna desligada';
  @override
  String get torchHint => 'Toque no botão para desligar e ligar de novo';

  @override
  String get bluetoothOff => 'Bluetooth desligado';
  @override
  String get bluetoothOn => 'Bluetooth ligado';
  @override
  String get bluetoothOffBody =>
      'Ative o Bluetooth para procurar aparelhos por perto.';
  @override
  String get bluetoothEnable => 'Ativar';
  @override
  String get bluetoothScanning => 'Procurando aparelhos…';
  @override
  String get bluetoothNone => 'Nenhum aparelho encontrado';
  @override
  String get bluetoothFailed => 'Não foi possível escanear. Ligue o Bluetooth.';
  @override
  String get bluetoothResults => 'Resultados';
  @override
  String get bluetoothNearby => 'Perto';
  @override
  String get bluetoothScanAgain => 'Escanear de novo';
  @override
  String get nearbyPermissionTitle => 'Permitir aparelhos próximos';
  @override
  String get nearbyPermissionBody =>
      'O Android exige a permissão para buscar aparelhos próximos (em versões mais antigas, a de localização). O Spectra só lista o que está ao redor e não guarda nem envia nada.';
  @override
  String bluetoothFound(int count) =>
      count == 1 ? '1 aparelho encontrado' : '$count aparelhos encontrados';
  @override
  String bluetoothScanningCount(int count) =>
      'Procurando… ${count == 1 ? '1 aparelho' : '$count aparelhos'}';
  @override
  String bluetoothKind(BluetoothKind kind) => switch (kind) {
    BluetoothKind.audio => 'Áudio',
    BluetoothKind.speaker => 'Caixa de som',
    BluetoothKind.wearable => 'Vestível',
    BluetoothKind.phone => 'Celular',
    BluetoothKind.computer => 'Computador',
    BluetoothKind.peripheral => 'Periférico',
    BluetoothKind.health => 'Saúde',
    BluetoothKind.lowEnergy => 'Bluetooth LE',
    BluetoothKind.other => 'Aparelho',
  };

  @override
  String get fingerprintPromptTitle => 'Spectra';
  @override
  String get fingerprintPromptSubtitle => 'Confirme sua identidade';
  @override
  String get fingerprintPromptDescription =>
      'Toque no sensor de impressão digital';
  @override
  String get fingerprintPromptCancel => 'Cancelar';
  @override
  String get fingerprintNote =>
      'Janela do Android · o Spectra só recebe se deu certo ou não';
  @override
  String get fingerprintNoneEnrolled => 'Nenhuma digital cadastrada';
  @override
  String get fingerprintUnavailable =>
      'Este aparelho não pode usar a digital agora';
  @override
  String get fingerprintRetry => 'Tentar de novo';

  @override
  String get volumeTitle => 'Volume';
  @override
  String get volumeUpLabel => 'Volume +';
  @override
  String get volumeDownLabel => 'Volume −';
  @override
  String get volumeDetected => 'Detectado ✓';
  @override
  String get volumePressNow => 'Pressione agora';
  @override
  String get volumeNote => 'O volume não muda durante o teste';

  @override
  String get testsOverline => 'Testes interativos';
  @override
  String get testPill => 'Testar';
  @override
  String summaryHeadline(int passed, int available) =>
      '$passed de $available passaram';
  @override
  String? summaryDetail({
    required int failed,
    DateTime? last,
    required DateTime now,
  }) {
    final parts = [
      if (failed > 0) '$failed ${failed == 1 ? 'falhou' : 'falharam'}',
      if (last != null) 'último teste ${lastDate(last, now)}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  @override
  String get shortcutOverline => 'Testes de hardware';

  @override
  String get torchTurnOn => 'Ligar';
  @override
  String get torchTurnOff => 'Desligar';
  @override
  String get toneIdle => 'Toque o tom de teste';
  @override
  String get tonePlay => 'Tocar tom';
  @override
  String get toneStop => 'Parar';
  @override
  String get vibrationIdle => 'Sinta a vibração';
  @override
  String get vibrate => 'Vibrar';
  @override
  String get vibrationLength => '1 s';
  @override
  String get micIdle => 'Grave e ouça';
  @override
  String get micRecord => 'Gravar';
  @override
  String get micDone => 'Gravação tocada';
  @override
  String get lightDark => 'Escuro';
  @override
  String get lightBright => 'Claro';
  @override
  String get lightScaleMax => '10.000+';
  @override
  String get lightDone => 'Sensor de luz funcionando';
  @override
  String get proximityCover => 'Cubra o sensor';
  @override
  String get proximityDone => 'Sensor de proximidade funcionando';
  @override
  String get accelTilt => 'Incline o celular';
  @override
  String get accelDone => 'Todos os eixos se moveram';
  @override
  String get axesTitle => 'Eixos';
  @override
  String get chargerConnected => 'Cabo conectado';
  @override
  String get chargerRemoved => 'Cabo removido';
  @override
  String get chargingDone => 'Carregador detectado';
  @override
  String get fingerprintIdle => 'Toque no sensor';
  @override
  String get fingerprintScanning => 'Aguardando a digital…';
  @override
  String get fingerprintRecognized => 'Digital reconhecida';
  @override
  String get fingerprintRejected => 'Digital não reconhecida';
  @override
  String get fingerprintScan => 'Ler digital';
  @override
  String get volumePress => 'Aperte os botões de volume';
  @override
  String get volumeWaiting => 'Aguardando…';

  // ---- Permissions of the signal tests ---------------------------------

  @override
  String get permissionNeededTitle => 'Permissão necessária';
  @override
  String get permissionAllow => 'Permitir';
  @override
  String get permissionNotNow => 'Agora não';
  @override
  String get permissionOpenSettings => 'Abrir configurações';
  @override
  String get locationPermissionTitle => 'Permitir localização';
  @override
  String get locationPermissionBody =>
      'O Android exige a permissão de localização para listar redes Wi-Fi e '
      'ler o GPS. O Spectra não guarda nem envia a sua posição.';
  @override
  String get phonePermissionTitle => 'Permitir telefone';
  @override
  String get phonePermissionBody =>
      'O Android exige a permissão de telefone para ler o sinal e a '
      'operadora do chip. O Spectra não lê chamadas nem contatos.';
  @override
  String get permissionBlockedBody =>
      'A permissão foi recusada. Abra as configurações do app para permitir.';

  // ---- Wi-Fi ------------------------------------------------------------

  @override
  String get wifiScanning => 'Procurando redes…';
  @override
  String get wifiNone => 'Nenhuma rede encontrada';
  @override
  String get wifiFailed => 'Não foi possível escanear. Ligue o Wi-Fi.';
  @override
  String wifiFound(int count) =>
      count == 1 ? '1 rede encontrada' : '$count redes encontradas';
  @override
  String wifiConnectedTo(String ssid) => '$ssid · conectado';
  @override
  String get wifiResults => 'Resultados';
  @override
  String get wifiScanAgain => 'Escanear de novo';
  @override
  String get wifiConnected => 'Conectada';
  @override
  String get wifiSeen => 'Vista';
  @override
  String get wifiSecured => 'Protegida';
  @override
  String get wifiOpenNetwork => 'Aberta';
  @override
  String get wifiHidden => 'Rede oculta';

  // ---- GPS --------------------------------------------------------------

  @override
  String get gpsSearching => 'Procurando satélites…';
  @override
  String get gpsFailed => 'Não foi possível ler o GPS. Ligue a localização.';
  @override
  String gpsSatellites(int count) =>
      count == 1 ? '1 satélite' : '$count satélites';
  @override
  String gpsFixed(int count) => 'Posição fixada · ${gpsSatellites(count)}';
  @override
  String get gpsFixedNoCount => 'Posição fixada';
  @override
  String gpsSatellitesUsed(int used) => '$used em uso';
  @override
  String get gpsRestart => 'Reiniciar busca';

  // ---- SIM --------------------------------------------------------------

  @override
  String get simWaiting => 'Lendo o sinal do chip…';
  @override
  String get simNone => 'Nenhum chip encontrado';
  @override
  String get simNoSignal => 'Sem sinal';
  @override
  String get simCards => 'Cartões SIM';
  @override
  String simSlot(int slot) => 'SIM $slot';
  @override
  String get simRoaming => 'Roaming';
  @override
  String get simOn => 'Ligado';
  @override
  String get simOff => 'Desligado';
  @override
  String get simEsim => 'eSIM';
  @override
  String get simFailed => 'Não foi possível ler o sinal do chip.';

  // ---- Compass ----------------------------------------------------------

  @override
  String get compassNorth => 'N';
  @override
  String get compassEast => 'L';
  @override
  String get compassSouth => 'S';
  @override
  String get compassWest => 'O';
  @override
  String get compassWaiting => 'Procurando o campo magnético…';
  @override
  String compassHeading(String cardinal, int degrees) =>
      'Rumo $cardinal · $degrees°';
  @override
  String compassAccuracy(CompassAccuracy accuracy) => switch (accuracy) {
    CompassAccuracy.high => 'Precisão: alta',
    CompassAccuracy.medium => 'Precisão: média',
    CompassAccuracy.low => 'Precisão: baixa',
  };

  // ---- Gyroscope ----------------------------------------------------------

  @override
  String get gyroIdle => 'Gire o celular';
  @override
  String get gyroDone => 'Giro detectado';
  @override
  String gyroValue(double value) => '${_decimal(value, 2)} rad/s';

  // ---- Screen rotation ----------------------------------------------------

  @override
  String get rotationPortrait => 'Retrato';
  @override
  String get rotationLandscape => 'Paisagem';
  @override
  String get rotationReverse => 'Retrato invertido';
  @override
  String get rotationTurn => 'Vire para a paisagem';
  @override
  String get rotationDone => 'Retrato e paisagem detectados';

  // ---- Power button -------------------------------------------------------

  @override
  String get powerPress => 'Aperte o botão de energia';
  @override
  String get powerWake => 'Acenda a tela de novo';
  @override
  String get powerDone => 'Botão de energia funcionando';
  @override
  String get powerScreenOff => 'Tela apagada';
  @override
  String get powerScreenOn => 'Tela acesa';

  // ---- Cameras ------------------------------------------------------------

  @override
  String get cameraOpen => 'Abrir a câmera';
  @override
  String get cameraTake => 'Tirar foto';
  @override
  String get cameraAgain => 'Tirar outra foto';
  @override
  String get cameraOpening => 'Abrindo a câmera…';
  @override
  String get cameraRearReady => 'Câmera traseira pronta';
  @override
  String get cameraFrontReady => 'Câmera frontal pronta';
  @override
  String get cameraTaken => 'Foto tirada';
  @override
  String get cameraCancelled => 'Nenhuma foto tirada';

  // ---- Haptics ------------------------------------------------------------

  @override
  String hapticLabel(HapticEffect effect) => switch (effect) {
    HapticEffect.tick => 'Toque',
    HapticEffect.light => 'Leve',
    HapticEffect.medium => 'Médio',
    HapticEffect.strong => 'Forte',
    HapticEffect.doubleTick => 'Duplo',
  };
  @override
  String get hapticsIdle => 'Sinta cada intensidade';
  @override
  String hapticsPlayed(HapticEffect effect) => hapticLabel(effect);
  @override
  String get hapticsPlay => 'Tocar efeito';
  @override
  String get hapticsFailed => 'Este celular não vibra com intensidade';

  @override
  String ghz(double value) {
    final text = value == value.roundToDouble()
        ? value.round().toString()
        : value.toString();
    return '${text.replaceAll('.', ',')} GHz';
  }
}
