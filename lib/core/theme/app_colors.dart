import 'package:material_ui/material_ui.dart';

import 'app_accents.dart';

export 'app_accents.dart';

/// Semantic colour tokens of the design system, one instance per theme
/// mode. Names describe the role, never the hue: widgets read
/// `context.colors.primary`, so switching light/dark never touches a screen.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.primaryHover,
    required this.primarySubtle,
    required this.onPrimary,
    required this.primaryForeground,
    required this.chartSecondary,
    required this.screen,
    required this.card,
    required this.field,
    required this.raised,
    required this.sunken,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.link,
    required this.border,
    required this.borderStrong,
    required this.focus,
    required this.success,
    required this.successSubtle,
    required this.successStrong,
    required this.alert,
    required this.alertSubtle,
    required this.alertText,
    required this.alertStrong,
    required this.danger,
    required this.dangerSubtle,
    required this.dangerStrong,
    required this.info,
    required this.infoSubtle,
    required this.infoStrong,
    required this.scrim,
    required this.inverse,
    required this.onInverse,
    required this.inverseLink,
    required this.track,
    required this.grid,
    required this.divider,
    required this.accents,
  });

  /// Solid blue fill: the main button, the selected segment, the hero
  /// card, solid badges, progress fills. Whatever sits on it uses
  /// [onPrimary]. As text only at large sizes (the brand title); smaller
  /// blue text and icons use [primaryForeground].
  final Color primary;

  /// Pressed / hover state of the main action (darker, still under
  /// [onPrimary]).
  final Color primaryHover;

  /// Active chip background, highlighted icon, tonal band.
  final Color primarySubtle;

  /// Text and icons on solid [primary]: white in both themes.
  final Color onPrimary;

  /// Blue text and icons drawn on a surface ([screen], [card], [raised])
  /// or on [primarySubtle]: the selected tab, a tinted icon box, a tonal
  /// button. Never on a solid [primary] fill, which carries [onPrimary].
  /// Same as [primary] in light; a lighter blue in dark, where the solid
  /// fill is too dark to read on the dark surfaces.
  final Color primaryForeground;

  /// Second line of a chart that already draws a [primary] line (the
  /// battery under the CPU on the temperature card): a lighter blue that
  /// keeps 3:1 on [card] and stays apart from [primary] in both themes.
  final Color chartSecondary;

  /// Screen background.
  final Color screen;

  /// Cards and any content surface.
  final Color card;

  /// Inputs and editable areas.
  final Color field;

  /// Sheets, modals, popovers, menus.
  final Color raised;

  /// Tracks, progress background, inactive areas.
  final Color sunken;

  /// Titles, numbers, main content.
  final Color textPrimary;

  /// Body text and descriptions.
  final Color textSecondary;

  /// Metadata, captions, overlines.
  final Color textMuted;

  /// Disabled fields only — never real content.
  final Color textDisabled;

  /// Inline links and text actions.
  final Color link;

  /// Card outline and section divider.
  final Color border;

  /// Inputs, secondary buttons, table headers.
  final Color borderStrong;

  /// Focus ring (2px, 2px offset).
  final Color focus;

  /// Done, synced, validated.
  final Color success;

  /// Success band / badge background.
  final Color successSubtle;

  /// Solid green fill under a white icon (solid icon box, success
  /// button). The same in both themes: the dark [success] is too light
  /// for white.
  final Color successStrong;

  /// Pending, non-blocking warning.
  final Color alert;

  /// Warning band / badge background.
  final Color alertSubtle;

  /// Alert as text or a small glyph: the solid [alert] is too light to
  /// reach AA on a light surface.
  final Color alertText;

  /// Solid orange fill under a white icon (solid icon box). The same in
  /// both themes: [alert] is too light for white.
  final Color alertStrong;

  /// Error, overdue, irreversible action.
  final Color danger;

  /// Error band / badge background.
  final Color dangerSubtle;

  /// Solid red fill under a white icon (solid icon box). The same in both
  /// themes: the dark [danger] is too light for white.
  final Color dangerStrong;

  /// System information, contextual tip.
  final Color info;

  /// Info band background.
  final Color infoSubtle;

  /// Solid teal fill under a white icon (solid icon box). The same in
  /// both themes: the dark [info] is too light for white.
  final Color infoStrong;

  /// Overlay behind dialogs and sheets (42%).
  final Color scrim;

  /// Dark surface that stands out in both themes: the failure snackbar.
  final Color inverse;

  /// Text and icons on [inverse].
  final Color onInverse;

  /// Text action on [inverse] ("Tentar").
  final Color inverseLink;

  /// The colours the display test shows, in order: red, green, blue,
  /// white, black. Pure colours, the same in both themes, so a dead or
  /// stuck pixel shows.
  /// Empty part of a ring, bar or gauge track.
  final Color track;

  /// Hairlines across a chart plot.
  final Color grid;

  /// Divider between rows inside a card.
  final Color divider;

  /// The accent palette (violet, blue, green...), see [AppAccents].
  final AppAccents accents;

  /// Solid colour of [accent] in this theme.
  Color accent(AppAccent accent) => accents.of(accent).solid;

  /// Soft background of [accent] in this theme.
  Color accentTint(AppAccent accent) => accents.of(accent).tint;

  static const List<Color> testPattern = [
    Color(0xFFFF0000),
    Color(0xFF00FF00),
    Color(0xFF0000FF),
    Color(0xFFFFFFFF),
    Color(0xFF000000),
  ];

  static const light = AppColors(
    primary: Color(0xFF004AC6),
    primaryHover: Color(0xFF00379A),
    primarySubtle: Color(0xFFEDF3FE),
    onPrimary: Color(0xFFFFFFFF),
    primaryForeground: Color(0xFF004AC6),
    chartSecondary: Color(0xFF3F7BDC),
    screen: Color(0xFFF7F9FB),
    card: Color(0xFFFFFFFF),
    field: Color(0xFFFBFCFE),
    raised: Color(0xFFFFFFFF),
    sunken: Color(0xFFF1F4F9),
    textPrimary: Color(0xFF111C2E),
    textSecondary: Color(0xFF3C4A5E),
    textMuted: Color(0xFF6B7688),
    textDisabled: Color(0xFFB9C6DA),
    link: Color(0xFF004AC6),
    border: Color(0xFFE9EDF3),
    borderStrong: Color(0xFFDDE4EC),
    focus: Color(0xFF004AC6),
    success: Color(0xFF12855B),
    successSubtle: Color(0xFFE4F4EC),
    successStrong: Color(0xFF12855B),
    alert: Color(0xFFE0A008),
    alertSubtle: Color(0xFFFEF4DA),
    alertText: Color(0xFF946200),
    alertStrong: Color(0xFFB24A08),
    danger: Color(0xFFC81E1E),
    dangerSubtle: Color(0xFFFDE7E7),
    dangerStrong: Color(0xFFC81E1E),
    info: Color(0xFF0E7490),
    infoSubtle: Color(0xFFE2F1F5),
    infoStrong: Color(0xFF0E7490),
    scrim: Color(0x6B0B1628),
    inverse: Color(0xFF22304A),
    onInverse: Color(0xFFFFFFFF),
    inverseLink: Color(0xFF7FA6F2),
    track: Color(0xFFF1F5F9),
    grid: Color(0xFFE9EDF3),
    divider: Color(0xFFEEF2F6),
    accents: AppAccents.light,
  );

  static const dark = AppColors(
    primary: Color(0xFF2B6BE2),
    primaryHover: Color(0xFF2259C2),
    primarySubtle: Color(0xFF16294A),
    onPrimary: Color(0xFFFFFFFF),
    primaryForeground: Color(0xFF9FBDF0),
    chartSecondary: Color(0xFF9FBDF0),
    screen: Color(0xFF0E1626),
    card: Color(0xFF16213A),
    field: Color(0xFF1B2740),
    raised: Color(0xFF22304E),
    sunken: Color(0xFF0A111F),
    textPrimary: Color(0xFFF2F5FA),
    textSecondary: Color(0xFFAEBACD),
    textMuted: Color(0xFF7C8AA3),
    textDisabled: Color(0xFF55627A),
    link: Color(0xFF8FB7F5),
    border: Color(0xFF263450),
    borderStrong: Color(0xFF33456B),
    focus: Color(0xFF5B92F0),
    success: Color(0xFF3FBF8C),
    successSubtle: Color(0xFF12301F),
    successStrong: Color(0xFF12855B),
    alert: Color(0xFFF0B54B),
    alertSubtle: Color(0xFF3A2A12),
    alertText: Color(0xFFF0B54B),
    alertStrong: Color(0xFFB24A08),
    danger: Color(0xFFF27A7A),
    dangerSubtle: Color(0xFF3A1A1C),
    dangerStrong: Color(0xFFC81E1E),
    info: Color(0xFF5FC6DE),
    infoSubtle: Color(0xFF12303A),
    infoStrong: Color(0xFF0E7490),
    scrim: Color(0x6B0B1628),
    inverse: Color(0xFF1C2432),
    onInverse: Color(0xFFFFFFFF),
    inverseLink: Color(0xFF7FA6F2),
    track: Color(0xFF222C3A),
    grid: Color(0xFF222C3A),
    divider: Color(0xFF222C3A),
    accents: AppAccents.dark,
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? primaryHover,
    Color? primarySubtle,
    Color? onPrimary,
    Color? primaryForeground,
    Color? chartSecondary,
    Color? screen,
    Color? card,
    Color? field,
    Color? raised,
    Color? sunken,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textDisabled,
    Color? link,
    Color? border,
    Color? borderStrong,
    Color? focus,
    Color? success,
    Color? successSubtle,
    Color? successStrong,
    Color? alert,
    Color? alertSubtle,
    Color? alertText,
    Color? alertStrong,
    Color? danger,
    Color? dangerSubtle,
    Color? dangerStrong,
    Color? info,
    Color? infoSubtle,
    Color? infoStrong,
    Color? scrim,
    Color? inverse,
    Color? onInverse,
    Color? inverseLink,
    Color? track,
    Color? grid,
    Color? divider,
    AppAccents? accents,
  }) => AppColors(
    primary: primary ?? this.primary,
    primaryHover: primaryHover ?? this.primaryHover,
    primarySubtle: primarySubtle ?? this.primarySubtle,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryForeground: primaryForeground ?? this.primaryForeground,
    chartSecondary: chartSecondary ?? this.chartSecondary,
    screen: screen ?? this.screen,
    card: card ?? this.card,
    field: field ?? this.field,
    raised: raised ?? this.raised,
    sunken: sunken ?? this.sunken,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted: textMuted ?? this.textMuted,
    textDisabled: textDisabled ?? this.textDisabled,
    link: link ?? this.link,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    focus: focus ?? this.focus,
    success: success ?? this.success,
    successSubtle: successSubtle ?? this.successSubtle,
    successStrong: successStrong ?? this.successStrong,
    alert: alert ?? this.alert,
    alertSubtle: alertSubtle ?? this.alertSubtle,
    alertText: alertText ?? this.alertText,
    alertStrong: alertStrong ?? this.alertStrong,
    danger: danger ?? this.danger,
    dangerSubtle: dangerSubtle ?? this.dangerSubtle,
    dangerStrong: dangerStrong ?? this.dangerStrong,
    info: info ?? this.info,
    infoSubtle: infoSubtle ?? this.infoSubtle,
    infoStrong: infoStrong ?? this.infoStrong,
    scrim: scrim ?? this.scrim,
    inverse: inverse ?? this.inverse,
    onInverse: onInverse ?? this.onInverse,
    inverseLink: inverseLink ?? this.inverseLink,
    track: track ?? this.track,
    grid: grid ?? this.grid,
    divider: divider ?? this.divider,
    accents: accents ?? this.accents,
  );

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primarySubtle: Color.lerp(primarySubtle, other.primarySubtle, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryForeground: Color.lerp(
        primaryForeground,
        other.primaryForeground,
        t,
      )!,
      chartSecondary: Color.lerp(chartSecondary, other.chartSecondary, t)!,
      screen: Color.lerp(screen, other.screen, t)!,
      card: Color.lerp(card, other.card, t)!,
      field: Color.lerp(field, other.field, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      sunken: Color.lerp(sunken, other.sunken, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      link: Color.lerp(link, other.link, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSubtle: Color.lerp(successSubtle, other.successSubtle, t)!,
      successStrong: Color.lerp(successStrong, other.successStrong, t)!,
      alert: Color.lerp(alert, other.alert, t)!,
      alertSubtle: Color.lerp(alertSubtle, other.alertSubtle, t)!,
      alertText: Color.lerp(alertText, other.alertText, t)!,
      alertStrong: Color.lerp(alertStrong, other.alertStrong, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSubtle: Color.lerp(dangerSubtle, other.dangerSubtle, t)!,
      dangerStrong: Color.lerp(dangerStrong, other.dangerStrong, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSubtle: Color.lerp(infoSubtle, other.infoSubtle, t)!,
      infoStrong: Color.lerp(infoStrong, other.infoStrong, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      inverse: Color.lerp(inverse, other.inverse, t)!,
      onInverse: Color.lerp(onInverse, other.onInverse, t)!,
      inverseLink: Color.lerp(inverseLink, other.inverseLink, t)!,
      track: Color.lerp(track, other.track, t)!,
      grid: Color.lerp(grid, other.grid, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      accents: AppAccents.lerp(accents, other.accents, t),
    );
  }
}
