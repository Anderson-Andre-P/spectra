import 'package:flutter/painting.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Type scale of the design system (Inter). Styles carry no colour: widgets
/// apply `textPrimary` (or another role) from `context.colors`. Font sizes
/// follow the screen with `.sp`; the system text size (accessibility) still
/// applies on top, through `MediaQuery.textScaler`.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';
  static const String monoFamily = 'monospace';
  static const List<String> monoFallback = ['Menlo', 'Courier'];

  static const TextStyle _base = TextStyle(fontFamily: fontFamily);

  /// Onboarding, splash, welcome.
  static TextStyle get display => _base.copyWith(
    fontSize: 26.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.7,
  );

  /// The number of a load stepper ("45 kg").
  static TextStyle get metricLg => _base.copyWith(
    fontSize: 36.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
  );

  /// The number of a metric ("5,20 km").
  static TextStyle get metric => _base.copyWith(
    fontSize: 30.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
  );

  /// Screen and object title.
  static TextStyle get title => _base.copyWith(
    fontSize: 23.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.7,
  );

  /// Subtitle inside a long screen.
  static TextStyle get heading => _base.copyWith(
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  /// Card header.
  static TextStyle get section => _base.copyWith(
    fontSize: 14.5.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  /// Description, paragraph, list item.
  static TextStyle get body =>
      _base.copyWith(fontSize: 13.5.sp, fontWeight: FontWeight.w400);

  /// Body inside a dense card.
  static TextStyle get bodySmall =>
      _base.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.w400);

  /// Field label, button, link.
  static TextStyle get label =>
      _base.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.w700);

  /// Label of the selected bottom-bar tab.
  static TextStyle get navLabel =>
      _base.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w700);

  /// Supporting label, list row.
  static TextStyle get labelMedium =>
      _base.copyWith(fontSize: 12.sp, fontWeight: FontWeight.w500);

  /// Title of a settings row.
  static TextStyle get rowTitle =>
      _base.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w700);

  /// Metadata, timestamp.
  static TextStyle get caption =>
      _base.copyWith(fontSize: 11.5.sp, fontWeight: FontWeight.w400);

  /// Highlighted metadata.
  static TextStyle get captionBold =>
      _base.copyWith(fontSize: 11.5.sp, fontWeight: FontWeight.w700);

  /// Section divider — render in CAPS (`SectionOverline` does it).
  static TextStyle get overline => _base.copyWith(
    fontSize: 11.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.9,
  );

  /// Discreet group label — render in CAPS.
  static TextStyle get overlineRegular => _base.copyWith(
    fontSize: 10.5.sp,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.9,
  );

  /// Small auxiliary text.
  static TextStyle get micro =>
      _base.copyWith(fontSize: 10.sp, fontWeight: FontWeight.w400);

  static TextStyle get microMedium =>
      _base.copyWith(fontSize: 10.sp, fontWeight: FontWeight.w500);

  static TextStyle get microBold =>
      _base.copyWith(fontSize: 10.5.sp, fontWeight: FontWeight.w700);

  /// Label of the buttons at the bottom of a device test screen.
  static TextStyle get testAction =>
      _base.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700);

  /// Group label of the tests list (frame 36): the chart-title metrics —
  /// render in CAPS.
  static TextStyle get testGroup => chartTitle;

  /// Title of the Home shortcut to the tests (frame 37).
  static TextStyle get testShortcutTitle =>
      _base.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600);

  // Chart card ("Cartão de gráfico"). Each line is as tall as the frame's
  // text box (Inter's auto line height, rounded), so the card measures the
  // same 196 on every font.

  /// Title of a chart card — render in CAPS.
  static TextStyle get chartTitle => _base.copyWith(
    fontSize: 11.sp,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
    height: 13 / 11,
  );

  /// The reading of a chart card ([metric] on a 36 line).
  static TextStyle get chartValue => metric.copyWith(height: 36 / 30);

  /// The reading of a compact chart card (the Home's storage cards): 20 on a
  /// 24 line.
  static TextStyle get chartValueCompact =>
      metric.copyWith(fontSize: 20.sp, height: 24 / 20);

  /// Unit beside the reading of a chart card.
  static TextStyle get chartUnit => labelMedium.copyWith(height: 15 / 12);

  /// "mín. … · máx. …" under the reading; "Coletando dados…".
  static TextStyle get chartCaption => caption.copyWith(height: 14 / 11.5);

  /// Legend entries and axis ends of a chart card.
  static TextStyle get chartMicro => micro.copyWith(height: 12 / 10);

  // Home dashboard, on the frame's line heights like the chart card.

  /// "Spectra" at the top of the Home ([display] on a 31 line).
  static TextStyle get homeTitle =>
      display.copyWith(fontSize: 29.sp, height: 34 / 29);

  /// The reading of the Home's CPU card.
  static TextStyle get dashboardHeadline =>
      dashboardValue.copyWith(fontSize: 34.sp, letterSpacing: -1.2);

  /// The Home's subtitle and the hero card's detail line ([body] on 16).
  static TextStyle get homeLine => body.copyWith(height: 16 / 13.5);

  /// "SEU APARELHO" on the hero card — render in CAPS.
  static TextStyle get heroLabel => _base.copyWith(
    fontSize: 10.5.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.8,
  );

  /// CPU / RAM / BATTERY under a ring of the hero card — render in CAPS.
  static TextStyle get ringLabel => _base.copyWith(
    fontSize: 10.5.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
  );

  /// The phone's name on the hero card ([title] on a 28 line).
  static TextStyle get heroModel => title.copyWith(height: 28 / 23);

  // Redesign widgets (hero card, tiles, pills, chips).

  /// Overline of a hero card and label of a metric tile — render in CAPS.
  static TextStyle get tileLabel => _base.copyWith(
    fontSize: 10.5.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
  );

  /// The big number of a hero card.
  static TextStyle get heroValue => _base.copyWith(
    fontSize: 48.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.5,
    height: 58 / 48,
  );

  /// The bigger number of the battery hero.
  static TextStyle get heroValueLarge =>
      heroValue.copyWith(fontSize: 52.sp, height: 62 / 52);

  /// The unit beside the big number of a hero card.
  static TextStyle get heroUnit =>
      _base.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w700);

  /// Detail line under the big number of a hero card.
  static TextStyle get heroDetail =>
      _base.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.w400);

  /// "LIVE" pill text.
  static TextStyle get livePill =>
      _base.copyWith(fontSize: 9.5.sp, fontWeight: FontWeight.w700);

  /// The number of a metric tile.
  static TextStyle get tileValue => _base.copyWith(
    fontSize: 26.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
  );

  /// The number of a hardware list tile (unit in the same style) and of
  /// the wide one (the CPU's).
  static TextStyle get listValue => _base.copyWith(
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static TextStyle get listValueWide => listValue.copyWith(fontSize: 22.sp);

  /// What the wide hardware tile says under its label ("Tensor G3 · 9 cores").
  static TextStyle get listHeadline =>
      _base.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700);

  /// The number of a Home tile and the unit beside it.
  static TextStyle get dashboardValue => _base.copyWith(
    fontSize: 32.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
  );

  static TextStyle get dashboardUnit =>
      _base.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700);

  /// The load above a core's bar, its index and its clock below it.
  static TextStyle get coreLoad =>
      _base.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w700);

  static TextStyle get coreIndex =>
      _base.copyWith(fontSize: 10.sp, fontWeight: FontWeight.w700);

  static TextStyle get coreClock =>
      _base.copyWith(fontSize: 9.5.sp, fontWeight: FontWeight.w400);

  /// The unit at the end of a plot card's title row.
  static TextStyle get tileUnitSmall =>
      _base.copyWith(fontSize: 10.5.sp, fontWeight: FontWeight.w400);

  /// The caps label of a small figure ("CAPACITY").
  static TextStyle get miniLabel => _base.copyWith(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
  );

  /// The pixel counts around the phone of the Display page.
  static TextStyle get phoneLabel =>
      _base.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w700);

  /// The name and temperature of a zone on the thermal page.
  static TextStyle get zoneLabel =>
      _base.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.w700);

  /// The megapixels on a camera lens badge, the lens name and what it
  /// shoots with.
  static TextStyle get lensValue => _base.copyWith(
    fontSize: 22.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
  static TextStyle get lensName =>
      _base.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700);
  static TextStyle get lensDetail =>
      _base.copyWith(fontSize: 12.sp, fontWeight: FontWeight.w400);

  /// The name of a sensor in its row.
  static TextStyle get sensorName =>
      _base.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w700);

  /// A legend entry under a chart.
  static TextStyle get legendText =>
      _base.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w400);

  /// The amount in the middle of the storage donut.
  static TextStyle get donutValue => _base.copyWith(
    fontSize: 34.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
    height: 1.1,
  );

  /// The value of a spec tile.
  static TextStyle get specValue =>
      _base.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w700);

  /// Unit and caption of a metric tile.
  static TextStyle get tileUnit =>
      _base.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w700);

  /// Status pill, chip and section tab text.
  static TextStyle get pill =>
      _base.copyWith(fontSize: 11.5.sp, fontWeight: FontWeight.w700);

  /// Label in the middle of a ring gauge or donut.
  static TextStyle get gaugeValue => _base.copyWith(
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
  );

  /// Title of a metric card, written in caps, without the chart card's
  /// tracking.
  static TextStyle get metricTitle => chartTitle.copyWith(letterSpacing: 0);

  /// Codes and identifiers.
  static TextStyle get mono => TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: monoFallback,
    fontSize: 11.5.sp,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get monoBold => TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: monoFallback,
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
  );
}
