import 'package:flutter/painting.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Sizes of the "stage" illustrations of the interactive tests (signal
/// bars, radar, compass, phones, viewfinder, haptic pills), on the 390 wide
/// frame. Same rules as `AppSizes`: `.r` for boxes and radii, `.sp` for
/// fonts. Painted visuals draw on a design-unit canvas ([designSquare] and
/// the viewfinder frame) that the widget scales to the token size.
abstract final class AppStageSizes {
  // ---- Painted canvases (design units) --------------------------------
  /// The radar and the compass are drawn on a 200 x 200 canvas.
  static const double designSquare = 200;

  /// The gyroscope is drawn on a 170 x 170 canvas.
  static const double designGyro = 170;

  /// The viewfinder is drawn on a 300 x 190 canvas.
  static const double designFrameWidth = 300;
  static const double designFrameHeight = 190;

  /// Corner radii on the viewfinder's design-unit canvas.
  static const double designFrameRadius = 18;
  static const double designZoomRadius = 13;
  static const double designFocusRadius = 6;

  static double get radar => 200.r;
  static double get compass => 200.r;
  static double get gyro => 170.r;
  static double get viewfinderWidth => 300.r;
  static double get viewfinderHeight => 190.r;

  // ---- Wi-Fi bars -------------------------------------------------------
  static double get wifiBarWidth => 14.r;
  static double get wifiBarGap => 6.r;
  static double get wifiBarRadius => 4.r;
  static double get wifiTextGap => 10.r;
  static List<double> get wifiBarHeights => [18.r, 30.r, 42.r, 54.r];

  // ---- SIM signal bars --------------------------------------------------
  static double get signalBarWidth => 14.r;
  static double get signalBarGap => 6.r;
  static double get signalBarRadius => 4.r;
  static double get signalRowGap => 24.r;
  static double get signalTextGap => 4.r;
  static List<double> get signalBarHeights => [14.r, 26.r, 38.r, 50.r, 62.r];

  // ---- Power button -----------------------------------------------------
  static double get powerBodyWidth => 96.r;
  static double get powerBodyHeight => 166.r;
  static double get powerBodyInset => 8.r;
  static double get powerBodyRadius => 22.r;
  static double get powerScreenRadius => 14.r;
  static double get powerKeyWidth => 8.r;
  static double get powerKeyHeight => 44.r;
  static double get powerKeyRadius => 4.r;
  static double get powerKeyGap => 2.r;

  /// How far the side key sinks into the body when it is pressed.
  static double get powerKeyTravel => 2.r;
  static double get powerKeyGlow => 10.r;

  // ---- Screen rotation --------------------------------------------------
  static double get poseShort => 56.r;
  static double get poseLong => 100.r;
  static double get poseInset => 5.r;
  static double get poseRadius => 12.r;
  static double get poseScreenRadius => 8.r;
  static double get posesWidth => 300.r;
  static double get posesHeight => 110.r;

  // ---- Haptic intensity pills -------------------------------------------
  static double get hapticHeight => 40.r;
  static double get hapticPadding => 14.r;
  static double get hapticGap => 8.r;
  static double get hapticRadius => 20.r;
}

/// Text on the stage illustrations.
abstract final class AppStageText {
  static const _base = TextStyle(fontFamily: 'Inter');

  /// Reading under the Wi-Fi bars ("-52 dBm"), 13 bold.
  static TextStyle get wifiReading =>
      _base.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w700);

  /// Big reading beside the SIM bars, 26 bold.
  static TextStyle get signalReading => _base.copyWith(
    fontSize: 26.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
  );

  /// Technology line under it, 13.
  static TextStyle get signalDetail =>
      _base.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w400);

  /// Intensity pill of the haptics test, 12.5 bold.
  static TextStyle get hapticPill =>
      _base.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.w700);

  /// Zoom pill of the viewfinder, 12 bold. Drawn on a design-unit canvas:
  /// the size is not scaled here.
  static const TextStyle zoom = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppStageInk.onFrame,
  );

  /// N / E / S / W of the compass, 13 bold, on the design-unit canvas.
  static const TextStyle cardinal = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );
}

/// Colours that belong to what a stage draws, not to a theme role.
abstract final class AppStageInk {
  /// Brackets, face circle and zoom text over the viewfinder.
  static const Color onFrame = Color(0xFFFFFFFF);
  static const Color faceRing = Color(0xCCFFFFFF);

  /// The dark pill behind the zoom text (black at 40%).
  static const Color zoomPill = Color(0x66000000);

  /// The focus square (amber 400), the same in both themes.
  static const Color focus = Color(0xFFFBBF24);

  /// Gradient of the viewfinder, top to bottom.
  static const List<Color> frameLight = [Color(0xFF334155), Color(0xFF64748B)];
  static const List<Color> frameDark = [Color(0xFF1E293B), Color(0xFF475569)];
}
