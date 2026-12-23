import '../domain/entities/action_outcomes.dart';
import '../domain/entities/device_test.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/entities/signal_readings.dart';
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

  static const _colors = ['Red', 'Green', 'Blue', 'White', 'Black', 'Gradient'];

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
  String get skipTest => 'Skip test';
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
    DeviceTest.haptics => 'Haptics',
    DeviceTest.powerButton => 'Power button',
    DeviceTest.compass => 'Compass',
    DeviceTest.gyroscope => 'Gyroscope',
    DeviceTest.rotation => 'Screen rotation',
    DeviceTest.wifi => 'Wi-Fi',
    DeviceTest.gps => 'GPS',
    DeviceTest.sim => 'SIM signal',
    DeviceTest.rearCamera => 'Rear camera',
    DeviceTest.frontCamera => 'Front camera',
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
    DeviceTest.bluetooth =>
      'Keep a Bluetooth device nearby. It should appear in the list.',
    DeviceTest.flashlight => 'Look at the back of the phone, near the camera.',
    DeviceTest.fingerprint => 'Use a finger already enrolled on the device.',
    DeviceTest.volumeUp || DeviceTest.volumeDown =>
      'Press the volume up button, then the volume down button.',
    DeviceTest.haptics =>
      'Play each effect and compare how strong each one is.',
    DeviceTest.powerButton =>
      'Press the power button: the screen turns off and on again.',
    DeviceTest.compass =>
      'Rotate the phone. The needle should keep pointing north.',
    DeviceTest.gyroscope =>
      'Turn the phone around each axis. The rings react to the speed.',
    DeviceTest.rotation => 'Turn the phone sideways. The screen should follow.',
    DeviceTest.wifi =>
      'Check that the phone sees nearby networks and keeps a stable signal.',
    DeviceTest.gps =>
      'Go near a window or outdoors. The test passes when a position is fixed.',
    DeviceTest.sim => 'Check the carrier name and signal strength of each SIM.',
    DeviceTest.rearCamera => 'Take a photo and check the focus and the color.',
    DeviceTest.frontCamera =>
      'Frame your face and take a photo. Check focus and exposure.',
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
    DeviceTest.haptics => 'Did you feel the difference between the effects?',
    DeviceTest.compass => 'Does the needle point north?',
    DeviceTest.gyroscope => 'Did the rings react to the rotation?',
    DeviceTest.wifi => 'Did the phone find the right networks?',
    DeviceTest.bluetooth => 'Did the phone find the Bluetooth devices?',
    DeviceTest.gps => 'Was a position fixed?',
    DeviceTest.sim => 'Does the SIM show its carrier and signal?',
    DeviceTest.rearCamera => 'Is the photo sharp, with the right color?',
    DeviceTest.frontCamera => 'Is the photo sharp and well exposed?',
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
  String get displayIdle => 'Check the screen colors';

  @override
  String get displayStart => 'Start color test';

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
      'Turn Bluetooth on to look for devices nearby.';
  @override
  String get bluetoothEnable => 'Turn on';
  @override
  String get bluetoothScanning => 'Looking for devices…';
  @override
  String get bluetoothNone => 'No device found';
  @override
  String get bluetoothFailed => 'Could not scan. Turn Bluetooth on.';
  @override
  String get bluetoothResults => 'Results';
  @override
  String get bluetoothNearby => 'Nearby';
  @override
  String get bluetoothScanAgain => 'Scan again';
  @override
  String get nearbyPermissionTitle => 'Allow nearby devices';
  @override
  String get nearbyPermissionBody =>
      'Android requires the nearby-devices permission (location on older versions) to look for Bluetooth devices. Spectra only lists what is around and neither stores nor sends anything.';
  @override
  String bluetoothFound(int count) =>
      count == 1 ? '1 device found' : '$count devices found';
  @override
  String bluetoothScanningCount(int count) =>
      'Scanning… ${count == 1 ? '1 device' : '$count devices'}';
  @override
  String bluetoothKind(BluetoothKind kind) => switch (kind) {
    BluetoothKind.audio => 'Audio',
    BluetoothKind.speaker => 'Speaker',
    BluetoothKind.wearable => 'Wearable',
    BluetoothKind.phone => 'Phone',
    BluetoothKind.computer => 'Computer',
    BluetoothKind.peripheral => 'Peripheral',
    BluetoothKind.health => 'Health',
    BluetoothKind.lowEnergy => 'Bluetooth LE',
    BluetoothKind.other => 'Device',
  };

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

  // ---- Permissions of the signal tests ---------------------------------

  @override
  String get permissionNeededTitle => 'Permission needed';
  @override
  String get permissionAllow => 'Allow';
  @override
  String get permissionNotNow => 'Not now';
  @override
  String get permissionOpenSettings => 'Open settings';
  @override
  String get locationPermissionTitle => 'Allow location';
  @override
  String get locationPermissionBody =>
      'Android requires the location permission to list Wi-Fi networks and '
      'read the GPS. Spectra neither stores nor sends your position.';
  @override
  String get phonePermissionTitle => 'Allow phone';
  @override
  String get phonePermissionBody =>
      'Android requires the phone permission to read the signal and carrier '
      'of the SIM. Spectra does not read calls or contacts.';
  @override
  String get permissionBlockedBody =>
      'The permission was refused. Open the app settings to allow it.';

  // ---- Wi-Fi ------------------------------------------------------------

  @override
  String get wifiScanning => 'Looking for networks…';
  @override
  String get wifiNone => 'No network found';
  @override
  String get wifiFailed => 'Could not scan. Turn Wi-Fi on.';
  @override
  String wifiFound(int count) =>
      count == 1 ? '1 network found' : '$count networks found';
  @override
  String wifiConnectedTo(String ssid) => '$ssid · connected';
  @override
  String get wifiResults => 'Results';
  @override
  String get wifiScanAgain => 'Scan again';
  @override
  String get wifiConnected => 'Connected';
  @override
  String get wifiSeen => 'Seen';
  @override
  String get wifiSecured => 'Secured';
  @override
  String get wifiOpenNetwork => 'Open';
  @override
  String get wifiHidden => 'Hidden network';

  // ---- GPS --------------------------------------------------------------

  @override
  String get gpsSearching => 'Looking for satellites…';
  @override
  String get gpsFailed => 'Could not read the GPS. Turn location on.';
  @override
  String gpsSatellites(int count) =>
      count == 1 ? '1 satellite' : '$count satellites';
  @override
  String gpsFixed(int count) => 'Position fixed · ${gpsSatellites(count)}';
  @override
  String get gpsFixedNoCount => 'Position fixed';
  @override
  String gpsSatellitesUsed(int used) => '$used in use';
  @override
  String get gpsRestart => 'Restart search';

  // ---- SIM --------------------------------------------------------------

  @override
  String get simWaiting => 'Reading the SIM signal…';
  @override
  String get simNone => 'No SIM found';
  @override
  String get simNoSignal => 'No signal';
  @override
  String get simCards => 'SIM cards';
  @override
  String simSlot(int slot) => 'SIM $slot';
  @override
  String get simRoaming => 'Roaming';
  @override
  String get simOn => 'On';
  @override
  String get simOff => 'Off';
  @override
  String get simEsim => 'eSIM';
  @override
  String get simFailed => 'Could not read the SIM signal.';

  // ---- Compass ----------------------------------------------------------

  @override
  String get compassNorth => 'N';
  @override
  String get compassEast => 'E';
  @override
  String get compassSouth => 'S';
  @override
  String get compassWest => 'W';
  @override
  String get compassWaiting => 'Looking for the magnetic field…';
  @override
  String compassHeading(String cardinal, int degrees) =>
      'Heading $cardinal · $degrees°';
  @override
  String compassAccuracy(CompassAccuracy accuracy) => switch (accuracy) {
    CompassAccuracy.high => 'Accuracy: high',
    CompassAccuracy.medium => 'Accuracy: medium',
    CompassAccuracy.low => 'Accuracy: low',
  };

  // ---- Gyroscope ----------------------------------------------------------

  @override
  String get gyroIdle => 'Rotate the phone';
  @override
  String get gyroDone => 'Rotation detected';
  @override
  String gyroValue(double value) => '${_decimal(value, 2)} rad/s';

  // ---- Screen rotation ----------------------------------------------------

  @override
  String get rotationPortrait => 'Portrait';
  @override
  String get rotationLandscape => 'Landscape';
  @override
  String get rotationReverse => 'Upside down';
  @override
  String get rotationTurn => 'Rotate to landscape';
  @override
  String get rotationDone => 'Portrait and landscape detected';

  // ---- Power button -------------------------------------------------------

  @override
  String get powerPress => 'Press the power button';
  @override
  String get powerWake => 'Turn the screen on again';
  @override
  String get powerDone => 'Power button works';
  @override
  String get powerScreenOff => 'Screen off';
  @override
  String get powerScreenOn => 'Screen on';

  // ---- Cameras ------------------------------------------------------------

  @override
  String get cameraOpen => 'Open the camera';
  @override
  String get cameraTake => 'Take photo';
  @override
  String get cameraAgain => 'Take another photo';
  @override
  String get cameraOpening => 'Opening the camera…';
  @override
  String get cameraRearReady => 'Rear camera ready';
  @override
  String get cameraFrontReady => 'Front camera ready';
  @override
  String get cameraTaken => 'Photo taken';
  @override
  String get cameraCancelled => 'No photo taken';

  // ---- Haptics ------------------------------------------------------------

  @override
  String hapticLabel(HapticEffect effect) => switch (effect) {
    HapticEffect.tick => 'Tick',
    HapticEffect.light => 'Light',
    HapticEffect.medium => 'Medium',
    HapticEffect.strong => 'Strong',
    HapticEffect.doubleTick => 'Double',
  };
  @override
  String get hapticsIdle => 'Feel each intensity';
  @override
  String hapticsPlayed(HapticEffect effect) => hapticLabel(effect);
  @override
  String get hapticsPlay => 'Play effect';
  @override
  String get hapticsFailed => 'This phone cannot vibrate at several strengths';

  @override
  String ghz(double value) {
    final text = value == value.roundToDouble()
        ? value.round().toString()
        : value.toString();
    return '${text.replaceAll('.', '.')} GHz';
  }
}
