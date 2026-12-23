import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import '../domain/entities/action_outcomes.dart';
import '../domain/entities/device_test.dart';
import '../domain/entities/motion_readings.dart';
import '../domain/entities/signal_readings.dart';
import '../domain/entities/test_run.dart';
import 'device_tests_strings_en.dart';
import 'device_tests_strings_es.dart';
import 'device_tests_strings_pt.dart';

/// Copy of the device tests (list, every test screen, results), one
/// implementation per language.
abstract class DeviceTestsStrings {
  const DeviceTestsStrings();

  static DeviceTestsStrings of(BuildContext context) =>
      switch (AppLanguage.of(context)) {
        AppLanguage.ptBr => const DeviceTestsStringsPt(),
        AppLanguage.enUs => const DeviceTestsStringsEn(),
        AppLanguage.es => const DeviceTestsStringsEs(),
      };

  /// Seconds the microphone test records.
  static const recordSeconds = 3;

  /// How [at] relates to [now]: 0 the same day, 1 the day before, else 2.
  static int dayOffset(DateTime at, DateTime now) {
    // UTC midnights: calendar days, immune to daylight saving changes.
    final a = DateTime.utc(at.year, at.month, at.day);
    final n = DateTime.utc(now.year, now.month, now.day);
    final days = n.difference(a).inDays;
    return days == 0 || days == 1 ? days : 2;
  }

  /// "14:32" (24 hours, zero padded).
  static String clock(DateTime at) =>
      '${at.hour.toString().padLeft(2, '0')}:'
      '${at.minute.toString().padLeft(2, '0')}';

  // ---- Shared ---------------------------------------------------------

  /// The tab and page title.
  String get pageTitle;
  String get testAll;
  String get passed;

  /// The failed badge and the "Falhou" button of every test.
  String get failed;
  String get notTested;
  String get unavailable;
  String get unavailableDetail;
  String get neverTested;
  String get skip;

  /// The outlined "Pular teste" button under the actions of the tests that
  /// pass by themselves.
  String get skipTest;
  String get retry;
  String get nextTest;
  String get finish;
  String get resultHeading;
  String get close;

  /// The home shortcut title ("Testar o aparelho").
  String get shortcutTitle;

  /// "Tela, som, sensores, botões e mais": the shortcut subtitle before
  /// the counts are read.
  String get shortcutDescription;

  /// "Tela, som, sensores, botões e mais · 7 de 16 passaram".
  String shortcutSubtitle(int passed, int available);

  /// The tests list when the stored results cannot be read.
  String get listErrorTitle;
  String get tryAgain;

  String name(DeviceTest test);
  String instruction(DeviceTest test);
  String group(TestGroup group);

  /// The question under a confirm test (the microphone asks after playback).
  String question(DeviceTest test);

  /// The badge text of [result]; none or skipped read "Não testado".
  String badge(TestResult? result) => switch (result) {
    TestResult.passed => passed,
    TestResult.failed => failed,
    TestResult.skipped || null => notTested,
  };

  /// The row subtitle: the run date, or "Ainda não testado".
  String rowDetail(TestRun? run, DateTime now) =>
      run == null ? neverTested : runDate(run.at, now);

  /// "Hoje, 14:32", "Ontem, 14:32" or "9 de dez., 14:32".
  String runDate(DateTime at, DateTime now);

  /// The lower-case form inside a sentence: "hoje, 14:35".
  String lastDate(DateTime at, DateTime now);

  /// "10 de 16 passaram · 2 falharam · último teste hoje, 14:35".
  String summaryLine({
    required int passed,
    required int available,
    required int failed,
    DateTime? last,
    required DateTime now,
  });

  // ---- Result state ---------------------------------------------------

  /// The title of the result state ("Tela passou").
  String resultTitle(DeviceTest test, TestResult result);

  /// The body of the result state: specific for display passed and
  /// microphone failed, generic otherwise.
  String resultBody(DeviceTest test, TestResult result);

  /// "Testado hoje às 14:32 · 8 de 16".
  String testedChip(DateTime at, DateTime now, int tested, int available);

  // ---- Display --------------------------------------------------------

  /// "Vermelho · 1 de 5" ([index] from 0).
  String displayColorCaption(int index, int total);

  /// The display test's state before it starts ("Verifique as cores da
  /// tela") and its main button ("Iniciar teste de cor").
  String get displayIdle;
  String get displayStart;

  // ---- Touchscreen ----------------------------------------------------

  /// "24 de 48 áreas tocadas"; also the grid's semantics label.
  String touchProgress(int touched, int total);

  // ---- Multitouch -----------------------------------------------------

  /// "3 toques" / "1 toque".
  String touches(int count);

  /// "Mínimo 2 · este aparelho aceita até 10"; only "Mínimo 2" when the
  /// phone does not report its [max].
  String multitouchLimits(int min, int? max);

  // ---- Loudspeaker and earpiece ---------------------------------------

  String get tonePlaying;

  /// "Volume de mídia em 70 %".
  String mediaVolume(int percent);

  String get earpiecePlaying;
  String get earpieceNote;

  /// Shown when headphones are plugged in and would take the sound.
  String get headphonesNotice;

  // ---- Microphone -----------------------------------------------------

  /// "Gravando… 0:02 de 0:03".
  String recording(int seconds);

  /// "Nível 68 % · acima do mínimo" or "abaixo do mínimo".
  String micLevel(int percent, {required bool aboveMinimum});

  String get micAfterNote;
  String get micPlayback;
  String get micDeniedTitle;
  String get micAllow;
  String get micPermissionTitle;
  String get micPermissionBody;
  String get micPermissionAllow;
  String get micPermissionNotNow;

  // ---- Light sensor ---------------------------------------------------

  String get lightUnit;
  String get lightLive;

  /// "Leitura inicial: 312 lx".
  String lightBaseline(int lux);
  String get lightCover;
  String get lightUncover;
  String get lightNeedMoreLight;

  // ---- Proximity ------------------------------------------------------

  String get proximityFar;
  String get proximityNear;
  String get proximityFarDetected;
  String get proximityNearDetected;
  String get proximityMoveAway;

  // ---- Accelerometer --------------------------------------------------

  /// "3,2 m/s²" with this language's decimal separator.
  String accelValue(double value);
  String get accelOk;
  String get accelMoveMore;

  /// The ball's semantics label: "Inclinação x 1,2, y −0,4".
  String ballSemantics(double x, double y);

  // ---- Charging -------------------------------------------------------

  String get chargingNow;
  String get notCharging;

  /// "1,8 A · 9 V · 82 %".
  String chargingValues(double amps, double volts, int percent);
  String get chargingPlug;
  String get chargingUnplug;

  // ---- Vibration ------------------------------------------------------

  String get vibrating;
  String get vibrationPattern;
  String get vibrateAgain;

  // ---- Flashlight -----------------------------------------------------

  String get torchOn;
  String get torchOff;
  String get torchHint;

  // ---- Bluetooth ------------------------------------------------------

  String get bluetoothOff;
  String get bluetoothOn;
  String get bluetoothOffBody;
  String get bluetoothEnable;
  String get bluetoothScanning;
  String get bluetoothNone;
  String get bluetoothFailed;
  String get bluetoothResults;

  /// The pill of a device the scan saw.
  String get bluetoothNearby;
  String get bluetoothScanAgain;
  String bluetoothFound(int count);

  /// "Procurando… 3 aparelhos": the title while the scan runs.
  String bluetoothScanningCount(int count);

  /// What a device is, from its class of device.
  String bluetoothKind(BluetoothKind kind);

  // ---- Fingerprint ----------------------------------------------------

  String get fingerprintPromptTitle;
  String get fingerprintPromptSubtitle;
  String get fingerprintPromptDescription;
  String get fingerprintPromptCancel;
  String get fingerprintNote;
  String get fingerprintNoneEnrolled;
  String get fingerprintUnavailable;
  String get fingerprintRetry;

  // ---- Volume keys ----------------------------------------------------

  /// The title of the shared screen ("Volume").
  String get volumeTitle;

  /// The keys as drawn on the volume visual.
  String get volumeUpGlyph => '+';
  String get volumeDownGlyph => '−';
  String get volumeUpLabel;
  String get volumeDownLabel;
  String get volumeDetected;
  String get volumePressNow;
  String get volumeNote;

  // ---- Tests list (redesign) -------------------------------------------

  /// The overline of the list's hero ("Testes interativos").
  String get testsOverline;

  /// The status pill of a test that was not tested yet ("Testar").
  String get testPill;

  /// "6 de 23 passaram".
  String summaryHeadline(int passed, int available);

  /// "2 falharam · último teste hoje, 14:35"; `null` when there is neither a
  /// failure nor a last run to tell.
  String? summaryDetail({
    required int failed,
    DateTime? last,
    required DateTime now,
  });

  /// The overline of the Home shortcut ("Testes de hardware").
  String get shortcutOverline;

  // ---- Test screens (redesign) -----------------------------------------

  /// Button: switch the LED on.
  String get torchTurnOn;

  /// Button: switch the LED off.
  String get torchTurnOff;

  /// Title before the tone plays.
  String get toneIdle;

  /// Button: start the tone.
  String get tonePlay;

  /// Button: stop the tone.
  String get toneStop;

  /// Title before the phone vibrates.
  String get vibrationIdle;

  /// Button: vibrate.
  String get vibrate;

  /// The length of the pattern, in the pulse.
  String get vibrationLength;

  /// Title before recording.
  String get micIdle;

  /// Button: start recording.
  String get micRecord;

  /// Title after the playback.
  String get micDone;

  /// Detection card: the sensor was covered.
  String get lightDark;

  /// Detection card: the sensor saw light.
  String get lightBright;

  /// The top of the light scale.
  String get lightScaleMax;

  /// Title once the light sensor passed.
  String get lightDone;

  /// Title while waiting for the cover.
  String get proximityCover;

  /// Title once the proximity sensor passed.
  String get proximityDone;

  /// Title while the phone is tilted.
  String get accelTilt;

  /// Title once every axis moved.
  String get accelDone;

  /// Overline of the axes card.
  String get axesTitle;

  /// Detection card: a charger was plugged in.
  String get chargerConnected;

  /// Detection card: the charger was taken out.
  String get chargerRemoved;

  /// Title once the charger test passed.
  String get chargingDone;

  /// Title before the prompt.
  String get fingerprintIdle;

  /// Title while the prompt shows.
  String get fingerprintScanning;

  /// Title once recognized.
  String get fingerprintRecognized;

  /// Title when not recognized.
  String get fingerprintRejected;

  /// Button: show the prompt.
  String get fingerprintScan;

  /// Title of the volume keys test.
  String get volumePress;

  /// Detection card: key not pressed yet.
  String get volumeWaiting;

  // ---- Permissions of the signal tests ---------------------------------

  String get permissionNeededTitle;
  String get permissionAllow;
  String get permissionNotNow;
  String get permissionOpenSettings;
  String get locationPermissionTitle;
  String get locationPermissionBody;
  String get phonePermissionTitle;
  String get phonePermissionBody;
  String get nearbyPermissionTitle;
  String get nearbyPermissionBody;
  String get permissionBlockedBody;

  // ---- Wi-Fi ------------------------------------------------------------

  String get wifiScanning;
  String get wifiNone;
  String get wifiFailed;
  String wifiFound(int count);

  /// "Home-5G · conectado".
  String wifiConnectedTo(String ssid);
  String get wifiResults;
  String get wifiScanAgain;
  String get wifiConnected;
  String get wifiSeen;
  String get wifiSecured;
  String get wifiOpenNetwork;
  String get wifiHidden;

  // ---- GPS --------------------------------------------------------------

  String get gpsSearching;
  String get gpsFailed;
  String gpsSatellites(int count);

  /// "Posição fixada · 14 satélites".
  String gpsFixed(int count);
  String get gpsFixedNoCount;

  /// "8 em uso".
  String gpsSatellitesUsed(int used);
  String get gpsRestart;

  // ---- SIM --------------------------------------------------------------

  String get simWaiting;
  String get simNone;
  String get simNoSignal;
  String get simCards;

  /// "Chip 1" ([slot] from 1).
  String simSlot(int slot);
  String get simRoaming;
  String get simOn;
  String get simOff;
  String get simEsim;
  String get simFailed;

  // ---- Compass ----------------------------------------------------------

  String get compassNorth;
  String get compassEast;
  String get compassSouth;
  String get compassWest;
  String get compassWaiting;

  /// "Rumo NE · 32°".
  String compassHeading(String cardinal, int degrees);
  String compassAccuracy(CompassAccuracy accuracy);

  // ---- Gyroscope ----------------------------------------------------------

  String get gyroIdle;
  String get gyroDone;
  String gyroValue(double value);

  // ---- Screen rotation ----------------------------------------------------

  String get rotationPortrait;
  String get rotationLandscape;
  String get rotationReverse;
  String get rotationTurn;
  String get rotationDone;

  // ---- Power button -------------------------------------------------------

  String get powerPress;
  String get powerWake;
  String get powerDone;
  String get powerScreenOff;
  String get powerScreenOn;

  // ---- Cameras ------------------------------------------------------------

  String get cameraOpen;
  String get cameraTake;
  String get cameraAgain;
  String get cameraOpening;
  String get cameraRearReady;
  String get cameraFrontReady;
  String get cameraTaken;
  String get cameraCancelled;

  // ---- Haptics ------------------------------------------------------------

  String hapticLabel(HapticEffect effect);
  String get hapticsIdle;
  String hapticsPlayed(HapticEffect effect);
  String get hapticsPlay;
  String get hapticsFailed;

  // ---- Units ----------------------------------------------------------------

  /// "−52 dBm" (a real minus sign).
  String dbm(int value) => '${value < 0 ? '−' : ''}${value.abs()} dBm';

  /// "5 GHz" or "2,4 GHz" (the decimal separator of the language).
  String ghz(double value);

  /// "42 µT" (the field strength, rounded).
  String microtesla(double value) => '${value.round()} µT';

  /// "−23.5505": four decimals, a dot and a real minus sign in every
  /// language (coordinates are written the same everywhere).
  String coordinate(double value) =>
      value.toStringAsFixed(4).replaceAll('-', '−');
}
