import '../domain/entities/device_test.dart';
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

  static const _colors = ['Vermelho', 'Verde', 'Azul', 'Branco', 'Preto'];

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
    DeviceTest.bluetooth => 'O teste passa quando o Bluetooth estiver ligado.',
    DeviceTest.flashlight =>
      'Olhe para a parte de trás do celular, perto da câmera.',
    DeviceTest.fingerprint => 'Use um dedo já cadastrado no aparelho.',
    DeviceTest.volumeUp || DeviceTest.volumeDown =>
      'Aperte o botão de aumentar e depois o de diminuir volume.',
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
      'Ative o Bluetooth para concluir o teste. O Spectra só confere se o '
      'adaptador liga.';
  @override
  String get bluetoothEnable => 'Ativar';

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
}
