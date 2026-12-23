import 'package:flutter/painting.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Sizes of the device test screens (the redesign's "Teste" stage card, its
/// visuals, the buttons and the detection cards). Same rules as
/// `AppSizes`: heights, radii and squares scale with `.r`, fonts with `.sp`,
/// on the 390 wide frame.
abstract final class AppTestSizes {
  /// Padding of the stage card and the gap between its visual, title and
  /// instruction.
  static double get stagePadding => 20.r;
  static double get stageGap => 14.r;
  static double get stageTextGap => 6.r;

  /// Height of the visual area of each test (the design's `h`).
  static double get visualDisplay => 130.r;
  static double get visualMultitouch => 170.r;
  static double get visualTorch => 190.r;
  static double get visualWave => 110.r;
  static double get visualMic => 112.r;
  static double get visualProximity => 110.r;
  static double get visualLight => 110.r;
  static double get visualPulse => 200.r;
  static double get visualFingerprint => 170.r;
  static double get visualVolume => 96.r;
  static double get visualAccelerometer => 170.r;
  static double get visualCharging => 124.r;
  static double get visualBluetooth => 150.r;
  static double get visualWifi => 90.r;
  static double get visualGps => 200.r;
  static double get visualSim => 80.r;
  static double get visualCompass => 200.r;
  static double get visualPower => 166.r;
  static double get visualGyroscope => 170.r;
  static double get visualRotation => 110.r;
  static double get visualCamera => 190.r;
  static double get visualHaptics => 90.r;

  /// Action buttons: 52 tall, 14 corners.
  static double get button => 52.r;
  static double get buttonRadius => 14.r;
  static double get buttonGap => 12.r;

  /// Detection card ("Detected" / "Waiting…").
  static double get detectRadius => 16.r;
  static double get detectPadding => 14.r;

  // ---- Torch glow (frame "Flashlight") -------------------------------
  static double get torchOuter => 200.r;
  static double get torchMid => 140.r;
  static double get torchInner => 80.r;
  static double get torchCore => 30.r;

  // ---- Sound wave and microphone level -------------------------------
  static double get waveBar => 8.r;
  static double get waveBarMin => 8.r;
  static double get waveBarRadius => 4.r;
  static double get waveHeight => 110.r;

  /// The tallest bar of the sound wave, a little under its band.
  static double get wavePeak => 100.r;
  static double get micHeight => 80.r;

  // ---- Proximity ------------------------------------------------------
  static double get proximityRingOuter => 100.r;
  static double get proximityRingInner => 60.r;
  static double get proximityPhoneWidth => 50.r;
  static double get proximityPhoneHeight => 80.r;
  static double get proximityPhoneInset => 5.r;
  static double get phoneRadius => 12.r;
  static double get phoneScreenRadius => 8.r;

  // ---- Light scale -----------------------------------------------------
  static double get luxBar => 10.r;
  static double get luxMarker => 20.r;
  static double get luxBarRadius => 5.r;

  /// The marker overhangs the bar's ends by this much.
  static double get luxInset => 5.r;
  static double get luxMarkerStroke => 3.r;

  // ---- Vibration pulse ------------------------------------------------
  static double get pulseOuter => 200.r;
  static double get pulseMid => 160.r;
  static double get pulseInner => 120.r;
  static double get pulseCore => 40.r;
  static double get pulseStroke => 3.r;

  // ---- Fingerprint rings ----------------------------------------------
  static double get fingerprintOuter => 150.r;
  static double get fingerprintStroke => 4.r;
  static double get fingerprintCore => 14.r;

  // ---- Volume keys ------------------------------------------------------
  static double get volumeKeyWidth => 60.r;
  static double get volumeKeyHeight => 96.r;
  static double get volumeKeyRadius => 18.r;
  static double get volumeKeyGap => 30.r;

  // ---- Accelerometer bubble --------------------------------------------
  static double get levelDiameter => 170.r;
  static double get levelRing => 110.r;
  static double get levelBubble => 26.r;

  // ---- Axes card ---------------------------------------------------------
  static double get axisName => 14.r;
  static double get axisValue => 76.r;

  // ---- Charging ---------------------------------------------------------
  static double get plugWidth => 60.r;
  static double get plugHeight => 44.r;
  static double get plugPin => 10.r;
  static double get plugBody => 44.r;
  static double get batteryWidth => 70.r;
  static double get batteryHeight => 124.r;
  static double get batteryInset => 7.r;
  static double get batteryRadius => 18.r;
  static double get batteryFillRadius => 12.r;
  static double get batteryStroke => 2.r;

  // ---- Multi-touch -------------------------------------------------------
  static double get touchOuter => 52.r;
  static double get touchMid => 28.r;
  static double get touchCore => 12.r;

  // ---- Display swatches --------------------------------------------------
  static double get swatchWidth => 52.r;
  static double get swatchHeight => 70.r;
  static double get swatchRadius => 14.r;
  static double get swatchStroke => 3.r;

  // ---- Tests list --------------------------------------------------------
  static double get tileHeight => 76.r;
  static double get tileRadius => 18.r;
  static double get summaryRadius => 28.r;
  static double get progressTrack => 8.r;
  static double get runAllHeight => 40.r;
  static double get runAllRadius => 14.r;
}

/// Text of the device test screens.
abstract final class AppTestText {
  static const _base = TextStyle(fontFamily: 'Inter');

  /// "Is the light on?": the state of the stage card, 20 bold.
  static TextStyle get state => _base.copyWith(
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  /// The instruction of the stage card, 13 on 19.
  static TextStyle get instruction => _base.copyWith(
    fontSize: 13.sp,
    fontWeight: FontWeight.w400,
    height: 19 / 13,
  );

  /// Label of the action buttons, 14 bold.
  static TextStyle get button =>
      _base.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w700);

  /// The question above the result buttons, 13.
  static TextStyle get question =>
      _base.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w400);

  /// Name inside a detection card, 14 bold.
  static TextStyle get detectName =>
      _base.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w700);

  /// State inside a detection card, 12.5.
  static TextStyle get detectState =>
      _base.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.w400);

  /// The big reading of the light sensor, 44 bold.
  static TextStyle get bigReading => _base.copyWith(
    fontSize: 44.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.2,
  );

  /// Scale legend, 10.5.
  static TextStyle get legend =>
      _base.copyWith(fontSize: 10.5.sp, fontWeight: FontWeight.w400);

  /// A key of the volume test ("+" and "−"), 28 bold.
  static TextStyle get key =>
      _base.copyWith(fontSize: 28.sp, fontWeight: FontWeight.w700);

  /// Small bold label on a visual ("1 s", "5 / 10"), 11 to 13.
  static TextStyle get visualLabel =>
      _base.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w700);

  /// "1 s" in the core of the vibration pulse.
  static TextStyle get pulseLabel =>
      _base.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w700);

  /// "6 de 10 passaram" on the Home shortcut, 22 bold.
  static TextStyle get shortcutHeadline => _base.copyWith(
    fontSize: 22.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  /// Tile name of the tests list, 13.5 bold.
  static TextStyle get tileName =>
      _base.copyWith(fontSize: 13.5.sp, fontWeight: FontWeight.w700);

  /// "6 of 23 passed" in the summary hero, 24 bold.
  static TextStyle get summary => _base.copyWith(
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
  );
}

/// Colours that belong to what a test draws, not to a theme role: they are
/// the same in both themes except where noted.
abstract final class AppTestColors {
  /// The light scale of the light-sensor test, dark to bright. The dark end
  /// is deeper in the dark theme so it reads against the card.
  static List<Color> luxScale({required bool dark}) => [
    dark ? const Color(0xFF0B1220) : const Color(0xFF1E293B),
    const Color(0xFFFBBF24),
    const Color(0xFFFEF9C3),
  ];

  /// The battery fill, light at the top to deep at the bottom.
  static const Color batteryTop = Color(0xFF34D399);
  static const Color batteryBottom = Color(0xFF059669);

  /// The last step of the display test, and its sample: red through green
  /// to blue, corner to corner.
  static const LinearGradient displayGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF4444), Color(0xFF22C55E), Color(0xFF3B82F6)],
  );

  /// The glow of an LED that is on.
  static const Color torch = Color(0xFFFBBF24);
}
