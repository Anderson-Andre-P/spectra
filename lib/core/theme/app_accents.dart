import 'package:material_ui/material_ui.dart';

/// Hue of an accent: the colour language of the redesigned screens (each
/// hardware kind, chart series, chip or tile takes one). Names are hues on
/// purpose; the roles stay on `AppColors` (`primary`, `success`...).
enum AppAccent {
  violet,
  blue,
  green,
  sky,
  indigo,
  emerald,
  amber,
  orange,
  slate,
  gray,
  red,
}

/// A [solid] colour (line, dot, fill, icon) and its [tint] (the soft
/// background behind it).
@immutable
class AppAccentColor {
  const AppAccentColor(this.solid, this.tint);

  final Color solid;
  final Color tint;

  static AppAccentColor lerp(AppAccentColor a, AppAccentColor b, double t) =>
      AppAccentColor(
        Color.lerp(a.solid, b.solid, t)!,
        Color.lerp(a.tint, b.tint, t)!,
      );
}

/// The accent palette of one theme mode.
@immutable
class AppAccents {
  const AppAccents({
    required this.violet,
    required this.blue,
    required this.green,
    required this.sky,
    required this.indigo,
    required this.emerald,
    required this.amber,
    required this.orange,
    required this.slate,
    required this.gray,
    required this.red,
  });

  final AppAccentColor violet;
  final AppAccentColor blue;
  final AppAccentColor green;
  final AppAccentColor sky;
  final AppAccentColor indigo;
  final AppAccentColor emerald;
  final AppAccentColor amber;
  final AppAccentColor orange;
  final AppAccentColor slate;
  final AppAccentColor gray;
  final AppAccentColor red;

  static const light = AppAccents(
    violet: AppAccentColor(Color(0xFF7C3AED), Color(0xFFEDE9FE)),
    blue: AppAccentColor(Color(0xFF2563EB), Color(0xFFDBEAFE)),
    green: AppAccentColor(Color(0xFF10B981), Color(0xFFD1FAE5)),
    sky: AppAccentColor(Color(0xFF0284C7), Color(0xFFE0F2FE)),
    indigo: AppAccentColor(Color(0xFF6366F1), Color(0xFFE0E7FF)),
    emerald: AppAccentColor(Color(0xFF059669), Color(0xFFD1FAE5)),
    amber: AppAccentColor(Color(0xFFD97706), Color(0xFFFEF3C7)),
    orange: AppAccentColor(Color(0xFFEA580C), Color(0xFFFFEDD5)),
    slate: AppAccentColor(Color(0xFF475569), Color(0xFFE2E8F0)),
    // The design has no tint for gray: the track colour stands in.
    gray: AppAccentColor(Color(0xFFCBD5E1), Color(0xFFF1F5F9)),
    red: AppAccentColor(Color(0xFFDC2626), Color(0xFFFEE2E2)),
  );

  static const dark = AppAccents(
    violet: AppAccentColor(Color(0xFFA78BFA), Color(0xFF2A2250)),
    blue: AppAccentColor(Color(0xFF60A5FA), Color(0xFF1B2F52)),
    green: AppAccentColor(Color(0xFF34D399), Color(0xFF0F3B2C)),
    sky: AppAccentColor(Color(0xFF38BDF8), Color(0xFF0C3550)),
    indigo: AppAccentColor(Color(0xFF818CF8), Color(0xFF25295A)),
    emerald: AppAccentColor(Color(0xFF34D399), Color(0xFF0F3B2C)),
    amber: AppAccentColor(Color(0xFFFBBF24), Color(0xFF3A2C10)),
    orange: AppAccentColor(Color(0xFFFB923C), Color(0xFF3E2210)),
    slate: AppAccentColor(Color(0xFF94A3B8), Color(0xFF2A3445)),
    gray: AppAccentColor(Color(0xFF3A4556), Color(0xFF222C3A)),
    red: AppAccentColor(Color(0xFFF87171), Color(0xFF3F1D1D)),
  );

  AppAccentColor of(AppAccent accent) => switch (accent) {
    AppAccent.violet => violet,
    AppAccent.blue => blue,
    AppAccent.green => green,
    AppAccent.sky => sky,
    AppAccent.indigo => indigo,
    AppAccent.emerald => emerald,
    AppAccent.amber => amber,
    AppAccent.orange => orange,
    AppAccent.slate => slate,
    AppAccent.gray => gray,
    AppAccent.red => red,
  };

  static AppAccents lerp(AppAccents a, AppAccents b, double t) => AppAccents(
    violet: AppAccentColor.lerp(a.violet, b.violet, t),
    blue: AppAccentColor.lerp(a.blue, b.blue, t),
    green: AppAccentColor.lerp(a.green, b.green, t),
    sky: AppAccentColor.lerp(a.sky, b.sky, t),
    indigo: AppAccentColor.lerp(a.indigo, b.indigo, t),
    emerald: AppAccentColor.lerp(a.emerald, b.emerald, t),
    amber: AppAccentColor.lerp(a.amber, b.amber, t),
    orange: AppAccentColor.lerp(a.orange, b.orange, t),
    slate: AppAccentColor.lerp(a.slate, b.slate, t),
    gray: AppAccentColor.lerp(a.gray, b.gray, t),
    red: AppAccentColor.lerp(a.red, b.red, t),
  );
}

/// Gradient of a hero card (start to end, top-left to bottom-right). The
/// same in both themes: white text sits on it.
enum AppHeroTone {
  blue(Color(0xFF0A3A9E), Color(0xFF2F7BFF)),
  sky(Color(0xFF075985), Color(0xFF0EA5E9)),
  indigo(Color(0xFF3730A3), Color(0xFF6366F1)),
  violet(Color(0xFF4338CA), Color(0xFF818CF8)),
  night(Color(0xFF1E1B4B), Color(0xFF6366F1)),
  orange(Color(0xFF9A3412), Color(0xFFF97316)),
  teal(Color(0xFF0F766E), Color(0xFF14B8A6)),
  deepTeal(Color(0xFF134E4A), Color(0xFF14B8A6)),
  emerald(Color(0xFF065F46), Color(0xFF10B981));

  const AppHeroTone(this.start, this.end);

  final Color start;
  final Color end;

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [start, end],
  );
}

/// White at the strengths the design lays over a hero gradient (hex
/// alpha B3, CC, 26 and 1F).
abstract final class AppHeroInk {
  static const Color strong = Color(0xFFFFFFFF);
  static const Color detail = Color(0xCCFFFFFF);
  static const Color muted = Color(0xB3FFFFFF);
  static const Color pill = Color(0x26FFFFFF);
  static const Color box = Color(0x1FFFFFFF);

  /// The outline and the terminal of the battery drawing, and the mint it
  /// fills with, from top to bottom.
  static const Color outline = Color(0x80FFFFFF);
  static const Color terminal = Color(0x66FFFFFF);
  static const Color batteryTop = Color(0xFFA7F3D0);
  static const Color batteryBottom = Color(0xFF34D399);

  /// The dot of the LIVE pill.
  static const Color live = Color(0xFF34D399);

  /// The empty part of a ring drawn on the gradient.
  static const Color ringTrack = Color(0x33FFFFFF);

  /// The light arcs of the rings on the Home's gradient (blue 300, emerald
  /// 300, amber 300 and red 300 of the palette), the same in both themes.
  static const Color ringBlue = Color(0xFF93C5FD);
  static const Color ringMint = Color(0xFF6EE7B7);
  static const Color ringAmber = Color(0xFFFCD34D);
  static const Color ringRed = Color(0xFFFCA5A5);
}

/// The fill of a level slider (the display brightness) and its knob, the
/// same in both themes.
abstract final class AppSliderInk {
  static const Color amberFrom = Color(0xFFFBBF24);
  static const Color amberTo = Color(0xFFF59E0B);
  static const Color knob = Color(0xFFFFFFFF);
}

/// The screen of the phone drawn on the Display page: indigo to pink, the
/// same in both themes.
abstract final class AppPhoneInk {
  static const Color top = Color(0xFF4F46E5);
  static const Color bottom = Color(0xFFEC4899);
}

/// The cool-to-hot stops of a temperature scale: the same bright colours in
/// both themes (the dark palette's green, amber and red).
abstract final class AppScaleInk {
  static const Color cool = Color(0xFF34D399);
  static const Color warm = Color(0xFFFBBF24);
  static const Color hot = Color(0xFFF87171);
}
