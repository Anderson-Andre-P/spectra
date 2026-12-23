import '../domain/entities/device_test.dart';
import '../domain/entities/test_run.dart';
import 'device_tests_strings.dart';

/// [DeviceTestsStrings] in American English.
class DeviceTestsStringsEn extends DeviceTestsStrings {
  const DeviceTestsStringsEn();

  static const _months = [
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

  static const _colors = ['Red', 'Green', 'Blue', 'White', 'Black'];

  static String _decimal(double v, [int digits = 1]) =>
      v.toStringAsFixed(digits).replaceFirst('-', '−');

  @override
  String get pageTitle => 'Tests';
  @override
  String get testAll => 'Test all';
  @override
  String get passed => 'Passed';
  @override
  String get failed => 'Failed';
  @override
  String get notTested => 'Not tested';
  @override
  String get unavailable => 'Unavailable';
  @override
  String get unavailableDetail => 'Not available on this device';
  @override
  String get neverTested => 'Not tested yet';
  @override
  String get skip => 'Skip';
  @override
  String get retry => 'Retry';
  @override
  String get nextTest => 'Next test';
  @override
  String get finish => 'Finish';
  @override
  String get resultHeading => 'Test result';
  @override
  String get close => 'Close';
  @override
  String get shortcutTitle => 'Test the device';

  @override
  String get shortcutDescription => 'Screen, sound, sensors, buttons and more';

  @override
  String shortcutSubtitle(int passed, int available) =>
      '$shortcutDescription · $passed of $available passed';

  @override
  String get listErrorTitle => 'Could not read the tests';

  @override
  String get tryAgain => 'Try again';

  @override
  String name(DeviceTest test) => switch (test) {
    DeviceTest.display => 'Display',
    DeviceTest.touchscreen => 'Touchscreen',
    DeviceTest.multitouch => 'Multitouch',
    DeviceTest.loudspeaker => 'Loudspeaker',
    DeviceTest.earpiece => 'Call speaker',
    DeviceTest.microphone => 'Microphone',
    DeviceTest.vibration => 'Vibration',
    DeviceTest.lightSensor => 'Light sensor',
    DeviceTest.proximity => 'Proximity',
    DeviceTest.accelerometer => 'Accelerometer',
    DeviceTest.charging => 'Charging',
    DeviceTest.bluetooth => 'Bluetooth',
    DeviceTest.flashlight => 'Flashlight',
    DeviceTest.fingerprint => 'Fingerprint',
    DeviceTest.volumeUp => 'Volume +',
    DeviceTest.volumeDown => 'Volume −',
  };

  @override
  String instruction(DeviceTest test) => switch (test) {
    DeviceTest.display =>
      'Look for dead pixels, stains or wrong colors. Tap the screen to '
          'change the color.',
    DeviceTest.touchscreen =>
      'Swipe over every square until they all turn green.',
    DeviceTest.multitouch => 'Touch the area with two or more fingers at once.',
    DeviceTest.loudspeaker =>
      'Turn the volume up and hold the phone away from your ear.',
    DeviceTest.earpiece => 'Hold the top of the phone against your ear.',
    DeviceTest.microphone => 'Say something near the phone for 3 seconds.',
    DeviceTest.vibration => 'Hold the phone in your hand.',
    DeviceTest.lightSensor =>
      'The sensor is near the front camera, at the top of the screen.',
    DeviceTest.proximity =>
      'Cover the top of the screen with your hand, then move it away.',
    DeviceTest.accelerometer => 'Tilt the phone every way and roll the ball.',
    DeviceTest.charging => "Use the device's own charger and cable.",
    DeviceTest.bluetooth => 'The test passes once Bluetooth is on.',
    DeviceTest.flashlight => 'Look at the back of the phone, near the camera.',
    DeviceTest.fingerprint => 'Use a finger already enrolled on the device.',
    DeviceTest.volumeUp || DeviceTest.volumeDown =>
      'Press the volume up button, then the volume down button.',
  };

  @override
  String group(TestGroup group) => switch (group) {
    TestGroup.screen => 'Screen and touch',
    TestGroup.sound => 'Audio and haptics',
    TestGroup.buttons => 'Buttons',
    TestGroup.sensors => 'Motion and sensors',
    TestGroup.connectivity => 'Connectivity',
    TestGroup.camera => 'Camera and light',
    TestGroup.security => 'Security and power',
  };

  @override
  String question(DeviceTest test) => switch (test) {
    DeviceTest.display => 'Did you see any screen defect?',
    DeviceTest.loudspeaker => 'Did you hear the sound from the loudspeaker?',
    DeviceTest.earpiece => 'Did you hear the sound near your ear?',
    DeviceTest.microphone => 'Did you hear the recording?',
    DeviceTest.vibration => 'Did you feel the phone vibrate?',
    DeviceTest.flashlight => 'Did the flashlight turn on?',
    _ => '',
  };

  @override
  String runDate(DateTime at, DateTime now) {
    final time = DeviceTestsStrings.clock(at);
    return switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'Today, $time',
      1 => 'Yesterday, $time',
      _ => '${_months[at.month - 1]} ${at.day}, $time',
    };
  }

  @override
  String lastDate(DateTime at, DateTime now) {
    final time = DeviceTestsStrings.clock(at);
    return switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'today, $time',
      1 => 'yesterday, $time',
      _ => '${_months[at.month - 1]} ${at.day}, $time',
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
    final head = '$passed of $available passed';
    final middle = failed > 0 ? ' · $failed failed' : '';
    final tail = last == null ? '' : ' · last test ${lastDate(last, now)}';
    return '$head$middle$tail';
  }

  @override
  String resultTitle(DeviceTest test, TestResult result) =>
      '${name(test)} ${result == TestResult.passed ? 'passed' : 'failed'}';

  @override
  String resultBody(DeviceTest test, TestResult result) {
    if (test == DeviceTest.display && result == TestResult.passed) {
      return 'You confirmed the screen has no dead pixels, stains or wrong '
          'colors.';
    }
    if (test == DeviceTest.microphone && result == TestResult.failed) {
      return 'No sound was picked up in the 3 seconds. Check that nothing '
          'covers the microphone and try again.';
    }
    return result == TestResult.passed
        ? 'All good with this test.'
        : "Something didn't work as expected. Check it and try again.";
  }

  @override
  String testedChip(DateTime at, DateTime now, int tested, int available) {
    final time = DeviceTestsStrings.clock(at);
    final when = switch (DeviceTestsStrings.dayOffset(at, now)) {
      0 => 'today at $time',
      1 => 'yesterday at $time',
      _ => 'on ${_months[at.month - 1]} ${at.day} at $time',
    };
    return 'Tested $when · $tested of $available';
  }

  @override
  String displayColorCaption(int index, int total) =>
      '${_colors[index]} · ${index + 1} of $total';

  @override
  String touchProgress(int touched, int total) =>
      '$touched of $total areas touched';

  @override
  String touches(int count) => count == 1 ? '1 touch' : '$count touches';

  @override
  String multitouchLimits(int min, int? max) => max == null
      ? 'Minimum $min'
      : 'Minimum $min · this device supports up to $max';

  @override
  String get tonePlaying => 'Playing a 1 kHz tone';
  @override
  String mediaVolume(int percent) => 'Media volume at $percent %';
  @override
  String get earpiecePlaying => 'Playing on the call speaker';
  @override
  String get headphonesNotice => 'Unplug your headphones to run this test';
  @override
  String get earpieceNote => 'The sound is quiet, like in a call';

  @override
  String recording(int seconds) =>
      'Recording… 0:0$seconds of 0:0${DeviceTestsStrings.recordSeconds}';

  @override
  String micLevel(int percent, {required bool aboveMinimum}) =>
      'Level $percent % · ${aboveMinimum ? 'above' : 'below'} the minimum';

  @override
  String get micAfterNote => 'Then Spectra plays the recording back';
  @override
  String get micPlayback => 'Playing the recording…';
  @override
  String get micDeniedTitle => 'No microphone access';
  @override
  String get micAllow => 'Allow microphone';
  @override
  String get micPermissionTitle => 'Allow microphone';
  @override
  String get micPermissionBody =>
      'To test the microphone, Spectra records 3 seconds and plays it back. '
      'The recording stays in memory only and is never saved or sent.';
  @override
  String get micPermissionAllow => 'Allow';
  @override
  String get micPermissionNotNow => 'Not now';

  @override
  String get lightUnit => 'lx';
  @override
  String get lightLive => 'Live · ambient light sensor';
  @override
  String lightBaseline(int lux) => 'Starting reading: $lux lx';
  @override
  String get lightCover => 'Cover the sensor with your hand';
  @override
  String get lightUncover => 'Uncover the sensor';
  @override
  String get lightNeedMoreLight => 'Move to a brighter place';

  @override
  String get proximityFar => 'Far';
  @override
  String get proximityNear => 'Near';
  @override
  String get proximityFarDetected => 'Far detected';
  @override
  String get proximityNearDetected => 'Near detected';
  @override
  String get proximityMoveAway => 'Move your hand away again';

  @override
  String accelValue(double value) => '${_decimal(value)} m/s²';
  @override
  String get accelOk => '✓ ok';
  @override
  String get accelMoveMore => 'move more';
  @override
  String ballSemantics(double x, double y) =>
      'Tilt x ${_decimal(x)}, y ${_decimal(y)}';

  @override
  String get chargingNow => 'Charging';
  @override
  String get notCharging => 'Not charging';
  @override
  String chargingValues(double amps, double volts, int percent) =>
      '${_decimal(amps)} A · ${_decimal(volts, 0)} V · $percent %';
  @override
  String get chargingPlug => 'Plug in the charger';
  @override
  String get chargingUnplug => 'Unplug the charger';

  @override
  String get vibrating => 'Vibrating…';
  @override
  String get vibrationPattern => 'Pattern: short · long · short';
  @override
  String get vibrateAgain => 'Vibrate again';

  @override
  String get torchOn => 'Flashlight on';
  @override
  String get torchOff => 'Flashlight off';
  @override
  String get torchHint => 'Tap the button to turn it off and on again';

  @override
  String get bluetoothOff => 'Bluetooth off';
  @override
  String get bluetoothOn => 'Bluetooth on';
  @override
  String get bluetoothOffBody =>
      'Turn Bluetooth on to finish the test. Spectra only checks that the '
      'adapter turns on.';
  @override
  String get bluetoothEnable => 'Turn on';

  @override
  String get fingerprintPromptTitle => 'Spectra';
  @override
  String get fingerprintPromptSubtitle => 'Confirm your identity';
  @override
  String get fingerprintPromptDescription => 'Touch the fingerprint sensor';
  @override
  String get fingerprintPromptCancel => 'Cancel';
  @override
  String get fingerprintNote =>
      'Android window · Spectra only learns whether it worked';
  @override
  String get fingerprintNoneEnrolled => 'No fingerprint enrolled';
  @override
  String get fingerprintUnavailable =>
      'This device cannot use the fingerprint right now';
  @override
  String get fingerprintRetry => 'Try again';

  @override
  String get volumeTitle => 'Volume';
  @override
  String get volumeUpLabel => 'Volume +';
  @override
  String get volumeDownLabel => 'Volume −';
  @override
  String get volumeDetected => 'Detected ✓';
  @override
  String get volumePressNow => 'Press now';
  @override
  String get volumeNote => 'The volume does not change during the test';

  @override
  String get testsOverline => 'Interactive tests';
  @override
  String get testPill => 'Test';
  @override
  String summaryHeadline(int passed, int available) =>
      '$passed of $available passed';
  @override
  String? summaryDetail({
    required int failed,
    DateTime? last,
    required DateTime now,
  }) {
    final parts = [
      if (failed > 0) '$failed failed',
      if (last != null) 'last test ${lastDate(last, now)}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  @override
  String get shortcutOverline => 'Hardware tests';

  @override
  String get torchTurnOn => 'Turn on';
  @override
  String get torchTurnOff => 'Turn off';
  @override
  String get toneIdle => 'Play the test tone';
  @override
  String get tonePlay => 'Play tone';
  @override
  String get toneStop => 'Stop';
  @override
  String get vibrationIdle => 'Feel the vibration';
  @override
  String get vibrate => 'Vibrate';
  @override
  String get vibrationLength => '1 s';
  @override
  String get micIdle => 'Record and play back';
  @override
  String get micRecord => 'Start recording';
  @override
  String get micDone => 'Recording played';
  @override
  String get lightDark => 'Dark';
  @override
  String get lightBright => 'Bright';
  @override
  String get lightScaleMax => '10,000+';
  @override
  String get lightDone => 'Light sensor works';
  @override
  String get proximityCover => 'Cover the sensor';
  @override
  String get proximityDone => 'Proximity sensor works';
  @override
  String get accelTilt => 'Tilt the phone';
  @override
  String get accelDone => 'Every axis moved';
  @override
  String get axesTitle => 'Axes';
  @override
  String get chargerConnected => 'Cable connected';
  @override
  String get chargerRemoved => 'Cable removed';
  @override
  String get chargingDone => 'Charger detected';
  @override
  String get fingerprintIdle => 'Touch the sensor';
  @override
  String get fingerprintScanning => 'Waiting for the fingerprint…';
  @override
  String get fingerprintRecognized => 'Fingerprint recognized';
  @override
  String get fingerprintRejected => 'Fingerprint not recognized';
  @override
  String get fingerprintScan => 'Scan fingerprint';
  @override
  String get volumePress => 'Press the volume buttons';
  @override
  String get volumeWaiting => 'Waiting…';
}
