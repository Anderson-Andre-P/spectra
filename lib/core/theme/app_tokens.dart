import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

// Sizes follow the screen (flutter_screenutil_plus). Every token is the
// design-system number on the 390 × 844 `AppScreen.designSize` frame (the
// size of every FigCraft frame), scaled by kind: widths `.w`; heights,
// spacing, radii and square shapes (icons, avatars, controls) `.r`; fonts
// `.sp` (in `AppTypography`). Heights never use `.h`: a taller screen shows
// more content, it does not stretch a button, so a box keeps the design's
// proportions (`.r` is the smaller of the two ratios, the width on a
// phone). Widgets keep reading tokens, never `16.w` (golden rule 4). Not
// scaled, on purpose: the 44px minimum touch target, the focus ring and
// error border, hairlines, ratios and the full radius; durations and shadows
// neither. Values are getters, so they are not `const`.

/// The frame the sizes are designed on.
abstract final class AppScreen {
  static const Size designSize = Size(390, 844);
}

/// Spacing scale: base 4, named by size (not by number) so a step can be
/// tuned without renaming. Screen margin = [xl]; between cards = [md];
/// between sections = [x3l].
abstract final class AppSpacing {
  /// Hairline gap between tightly paired pieces (a day and its dots, a
  /// metric's label and value).
  static double get xxs => 2.r;

  /// 3, between [xxs] and [xs]: a metric card's value and its unit.
  static double get xxsPlus => 3.r;
  static double get xs => 4.r;

  /// 6, between [xs] and [sm]: the rows of a chart card.
  static double get xsPlus => 6.r;
  static double get sm => 8.r;

  /// 10, between [sm] and [md]: the entries of a chart legend.
  static double get smPlus => 10.r;
  static double get md => 12.r;

  /// 14, between [md] and [lg]: above and below a settings row that carries
  /// a subtitle.
  static double get mdPlus => 14.r;
  static double get lg => 16.r;

  /// 18, between [lg] and [xl]: inside the Home's hero card.
  static double get lgPlus => 18.r;
  static double get xl => 20.r;
  static double get x2l => 24.r;
  static double get x3l => 32.r;
  static double get x4l => 40.r;

  /// Horizontal margin of every screen.
  /// Padding of the taller hero of the battery (frame 08: 22 24 22 24).
  static EdgeInsets get heroRoomy =>
      EdgeInsets.symmetric(horizontal: x2l, vertical: 22.r);

  /// Padding of a hero card (frame: 20 20 20 24).
  static EdgeInsets get hero => EdgeInsets.fromLTRB(x2l, xl, xl, xl);

  static EdgeInsets get screen => EdgeInsets.symmetric(horizontal: xl);
}

/// Corner radius grows with the element: badge < chip < field/button < card
/// < sheet/modal. Nested radius = parent radius − parent padding.
abstract final class AppRadius {
  /// The speaker's corner of a chat bubble.
  static double get tail => 4.r;
  static double get xs => 6.r;

  /// 8, the solid tone badge in the header of a chart card.
  static double get badge => 8.r;
  static double get sm => 9.r;

  /// 10, between [sm] and [md]: day tiles, the settings icon box and the
  /// buttons of the mini stepper.
  static double get smPlus => 10.r;
  static double get md => 12.r;
  static double get lg => 16.r;

  /// 20, between [lg] and [xl]: the Home's hero card.
  static double get lgPlus => 20.r;
  static double get xl => 22.r;

  /// Large card of the redesign (frames: cards 16 / 20 / 24, hero 28).
  static double get x2l => 24.r;
  static double get x3l => 28.r;
  static const double full = 999;

  /// 26, the frame of the phone drawn on the Display page.
  static BorderRadius get brPhone => BorderRadius.all(Radius.circular(26.r));

  /// 3, a bar of a bar chart.
  static BorderRadius get brBar => BorderRadius.all(Radius.circular(3.r));
  static BorderRadius get brXs => BorderRadius.all(Radius.circular(xs));
  static BorderRadius get brBadge => BorderRadius.all(Radius.circular(badge));

  /// The slim core bars of the hardware list.
  static BorderRadius get brSlimBar => BorderRadius.all(Radius.circular(tail));

  /// 18, the spec tiles of a detail page.
  static BorderRadius get brSpec => BorderRadius.all(Radius.circular(18.r));
  static BorderRadius get brSm => BorderRadius.all(Radius.circular(sm));
  static BorderRadius get brSmPlus => BorderRadius.all(Radius.circular(smPlus));
  static BorderRadius get brMd => BorderRadius.all(Radius.circular(md));
  static BorderRadius get brLg => BorderRadius.all(Radius.circular(lg));
  static BorderRadius get brLgPlus => BorderRadius.all(Radius.circular(lgPlus));
  static BorderRadius get brX2l => BorderRadius.all(Radius.circular(x2l));
  static BorderRadius get brX3l => BorderRadius.all(Radius.circular(x3l));
  static BorderRadius get brXl => BorderRadius.all(Radius.circular(xl));
  static BorderRadius get brFull =>
      const BorderRadius.all(Radius.circular(full));

  /// 14, between field and card: toast, dialog icon box.
  static BorderRadius get brMdPlus => BorderRadius.all(Radius.circular(14.r));

  /// Top corners only — surfaces anchored to the bottom edge (bottom bar,
  /// bottom sheet).
  static BorderRadius get topXl =>
      BorderRadius.vertical(top: Radius.circular(xl));
}

/// Fixed component sizes from the design system.
abstract final class AppSizes {
  /// The brand mark on the splash.
  static double get splashMark => 96.r;

  /// Isolated call to action, onboarding.
  static double get buttonXl => 58.r;

  /// The screen's primary action (design system, section 09: 52px).
  static double get buttonLg => 52.r;

  /// "Continuar com …" identity-provider buttons (section 10: 48px).
  static double get socialButton => 48.r;
  static double get buttonMd => 44.r;
  static double get buttonSm => 38.r;

  /// Action inside a table or list row.
  static double get buttonXs => 30.r;
  static const double minTouchTarget = 44;
  static double get field => 48.r;

  /// Bottom bar without a system inset (design system: 64).
  static double get bottomNav => 64.r;

  /// Minimum height of the tabs when a system inset (home indicator, Android
  /// gesture/button bar) sits below them: the inset takes the rest of the 64
  /// instead of stacking on top of it.
  static double get bottomNavContent => 48.r;

  /// Tabs row of the bottom bar (design: 60, below a 1px top border).
  static double get navTabs => 60.r;

  /// Selected tab pill of the bottom bar.
  static double get navPill => 44.r;

  /// Width of an unselected, icon-only tab of the bottom bar.
  static double get navTab => 56.w;

  /// Largest text scale inside fixed-height bars (bottom navigation).
  static const double barTextScaleMax = 1.5;
  static double get chip => 32.r;

  /// Switch track and knob; checkbox and radio box.
  static double get switchWidth => 46.r;
  static double get switchHeight => 28.r;
  static double get switchKnob => 22.r;
  static double get switchInset => (switchHeight - switchKnob) / 2;
  static double get checkbox => 22.r;

  /// Round FAB side and extended FAB height.
  static double get fab => 58.r;
  static double get fabExtended => 52.r;

  /// Coloured bar at the start of a status tile.
  static double get statusBar => 4.w;

  /// Slider track thickness and handle diameter; the handle's touch
  /// target is [minTouchTarget].
  static double get sliderTrack => 6.r;
  static double get sliderThumb => 22.r;

  /// Step circle of the horizontal stepper; underline of the active tab.
  static double get stepCircle => 26.r;
  static const double tabIndicator = 2;

  /// Notification counter pill and the "new" dot.
  static double get counter => 20.r;

  /// Counter over an icon (the bell), ring included, and the ring that
  /// cuts it out of the icon below.
  static double get counterCompact => 18.r;
  static const double counterRing = 2;
  static double get newDot => 8.r;

  /// Determinate progress ring and its stroke.
  static double get progressRing => 56.r;
  static double get progressRingStroke => 6.r;

  /// Status dot on an avatar.
  static double get avatarStatus => 12.r;

  /// File-type badge (PDF, JPG, XLS) at the start of an attachment.
  static double get fileBadge => 40.r;

  /// Timeline dot and its halo; page indicator dot (the current one is
  /// [pageDotActive] wide).
  static double get timelineDot => 10.r;
  static double get timelineHalo => 18.r;
  static double get pageDot => 6.r;
  static double get pageDotActive => 18.r;

  /// Gap between the parts of a segmented bar.
  static const double barGap = 2;

  /// Segmented control (theme selector): the visible height of an option
  /// pill and of its track. The whole track height is the option's touch
  /// target, so a 36 pill still meets [minTouchTarget].
  static double get segment => 36.r;
  static double get segmentTrack => 46.r;

  /// Widest a chat bubble gets, as a share of the row.
  static const double bubbleMaxShare = .78;

  /// Media strip of a card, and the thumbnail of a horizontal card.
  static double get cardMedia => 104.r;
  static double get cardThumb => 112.w;

  /// Width of the numeric stepper (− value +).
  static double get numberStepper => 140.w;

  /// Button of the mini stepper (inside a 44px touch target) and the width
  /// of its value.
  static double get miniStepperButton => 32.r;
  static double get miniStepperValue => 44.w;

  /// Width of the load stepper card (label, value, − and + buttons).
  static double get loadStepper => 171.w;

  /// Icon box at the start of a settings row.
  static double get settingsIcon => 36.r;

  /// The glyph inside the [settingsIcon] box.
  static double get settingsGlyph => 20.r;

  /// Countdown ring: full screen, inside a card, and compact (beside other
  /// content). Its stroke is a share of the side.
  static double get countdownLg => 248.r;
  static double get countdownMd => 220.r;
  static double get countdownSm => 96.r;
  static const double countdownStrokeShare = .05;

  /// Day of the history strip: the number circle, its activity dot and the
  /// cell width; the goal tile is a square.
  static double get dayCircle => 32.r;
  static double get dayMark => 5.r;
  static double get dayCell => 44.w;
  static double get goalDay => 44.r;

  /// Height of the area chart inside a chart card.
  static double get areaChart => 88.r;

  /// Goal line across a bar chart.
  static const double chartGoalLine = 2;

  /// Icon box at the start of an attention band.
  static double get bandIcon => 24.r;
  static double get progressBar => 8.r;
  static double get iconBox => 40.r;
  static double get heroIcon => 80.r;
  static double get chart => 160.r;

  /// Thickness of the donut chart's ring.
  static double get donutRing => 26.r;
  static double get sheetHandleWidth => 36.w;
  static double get sheetHandleHeight => 4.r;
  static double get pill => 26.r;
  static double get listTileMin => 56.r;
  static double get modalMaxWidth => 340.w;
  static const double focusRing = 2;

  /// Gap between a control and its focus ring.
  static const double focusRingGap = 2;
  static const double errorBorder = 2;

  /// Dividers and 1px separators: never scaled, a hairline stays a hairline.
  static const double hairline = 1;

  /// Spinner inside a button.
  static double get spinner => 18.r;

  /// Status dot of a badge.
  static double get badgeDot => 6.r;

  /// Line chart stroke and point; slider handle ring; dashed outline.
  static double get chartStroke => 2.5.r;
  static double get chartDot => 4.r;
  static double get sliderRing => 2.5.r;
  static double get dash => 5.r;
  static double get dashGap => 4.r;

  /// The short line of a skeleton (a subtitle under a full line).
  static double get skeletonShortLine => 140.w;

  /// An image placed in a chat bubble.
  static double get chatMediaWidth => 200.w;
  static double get chatMediaHeight => 90.r;

  /// Icon box at the top of a dialog.
  static double get dialogIcon => 42.r;

  /// Round tone icon at the start of a toast.
  static double get toastIcon => 28.r;

  /// Solid tone badge in the header of a stat or chart card.
  static double get statBadge => 28.r;

  /// White glyph inside the chart card's [statBadge].
  static double get statBadgeIcon => 16.r;

  /// Plot of a chart card, its line and the colour dot of its legend.
  static double get chartPlot => 56.r;
  static double get chartLine => 2.r;
  static double get legendDot => 6.r;

  /// Widest the reading of a compact chart card grows before it shrinks to
  /// fit; the body beside it takes the rest of the row.
  static double get chartCompactReading => 80.w;

  /// Glyph at the end of a metric card's title, and the bar under its
  /// reading.
  static double get metricIcon => 24.r;
  static double get metricBar => 6.r;

  /// The bar of a core on the cores page.
  static double get coreBar => 10.r;

  /// The dot of a cluster's name and the width of a core's name column.
  static double get clusterDot => 10.r;
  static double get coreName => 70.w;

  /// Width of the load figure at the end of a core's row.
  static double get coreLoadText => 40.w;

  /// Toasts never grow wider than this on a tablet.
  static double get toastMaxWidth => 500.w;

  static double get avatarSm => 24.r;
  static double get avatarMd => 32.r;
  static double get avatarLg => 40.r;
  static double get avatarXl => 56.r;

  // Device test screens (frames 36–54).

  /// Header of a test screen (close, title, "Pular") and its round
  /// buttons.
  static double get testHeader => 60.r;
  static double get testHeaderButton => 40.r;

  /// Bottom bar of a test screen (Falhou / Passou / Repetir) and the glyph
  /// of its buttons; the outlined buttons draw a [testActionBorder] line.
  static double get testActions => 76.r;
  static double get testActionIcon => 24.r;
  static const double testActionBorder = 1.5;

  /// A row of the tests list and its chevron.
  static double get testRow => 60.r;
  static double get testRowChevron => 18.r;

  /// The widest a test row's result badge may grow, as a share of the row:
  /// at large text it ellipsizes instead of crowding out the test's name.
  static const double testBadgeMaxShare = .4;

  /// What sits between a tests-list card's edge and its rows: the card's 1
  /// border plus its 1 padding.
  static const double testCardInset = 2;

  /// The Home shortcut to the tests (frame 37): the glyph in its icon box,
  /// its chevron and the primary outline around it.
  static double get testShortcutGlyph => 22.r;
  static double get testShortcutChevron => 20.r;
  static const double testShortcutBorder = 2;

  /// Round icon of a running test, the round icon of a result, and the
  /// glyph inside either.
  static double get testHero => 140.r;
  static double get testResult => 120.r;
  static double get testHeroIcon => 56.r;

  /// Mark of a checklist step, its check glyph and the ring of a step
  /// not done yet.
  static double get testStepIcon => 24.r;
  static double get testStepCheck => 16.r;
  static const double testStepRing = 2;

  /// The colour dots under the display test's panel (frame 38): the shown
  /// colour is larger and ringed; white and black get a thin edge so they
  /// show on a screen of the same colour.
  static double get testColorDot => 12.r;
  static double get testColorDotCurrent => 16.r;
  static const double testColorDotRing = 2;
  static const double testColorDotEdge = 1;

  /// A cell of the touchscreen grid and the gap between cells (frame 39).
  /// Cells shrink below [testTouchCell] when the screen is short.
  static double get testTouchCell => 48.r;
  static double get testTouchGap => 7.r;

  /// The multitouch area (frame 40), at most this tall, and the ringed
  /// circle drawn under each finger.
  static double get testTouchArea => 400.r;
  static double get testFinger => 72.r;
  static const double testFingerRing = 2;

  // Redesign: hero card, rings, bars and charts.

  /// The big ring of the battery health card (frame 08) and its stroke.
  static double get ringGaugeLarge => 88.r;
  static double get ringGaugeLargeStroke => 10.r;

  /// A ring gauge (Home rings, CPU load) and its stroke.
  static double get ringGauge => 84.r;
  static double get ringGaugeStroke => 8.r;

  /// The smaller rings under the Home's phone card.
  static double get heroGauge => 68.r;
  static double get heroGaugeStroke => 7.r;

  /// A donut chart and its stroke.
  static double get donut => 140.r;
  static double get donutStroke => 18.r;

  /// The donut of the Storage page (frame 07) and its stroke.
  static double get donutLarge => 170.r;
  static double get donutLargeStroke => 22.r;

  /// Gap between two donut / segment slices, in degrees and in logical
  /// pixels.
  static const double donutGapDegrees = 3;
  static double get segmentGap => 2.r;

  /// The level slider of the display brightness: the track, the knob and
  /// its ring, and the box that holds them.
  static double get sliderThick => 10.r;
  static double get sliderKnob => 20.r;
  static const double sliderKnobRing = 4;
  static double get sliderBox => 24.r;

  /// Height of a segment bar and of a gradient scale.
  static double get segmentBar => 10.r;
  static double get gradientScale => 8.r;
  static double get gradientMarker => 14.r;
  static const double gradientMarkerBorder = 2;

  /// The ring of the marker on a temperature scale (frame 11).
  static const double scaleMarkerBorder = 3;

  /// The widest a bar of the battery current chart gets.
  static double get deltaBar => 8.r;

  /// A sparkline.
  static double get sparkline => 28.r;
  static double get sparklineWidth => 64.w;

  /// The wider line of a sensor row (frame 12).
  static double get sensorSparklineWidth => 72.w;

  /// Line charts of the redesign: the tall plot, the dashed threshold.
  static double get chartTall => 96.r;

  /// The plot of the battery current bars.
  static double get chartDelta => 88.r;

  /// The plot of several lines (the load of each cluster).
  static double get chartPlotLanes => 84.r;

  /// The CPU load plot of the Home and the equaliser of its GPU tile.
  static double get chartHome => 68.r;
  static double get equalizerHome => 32.r;

  /// A bar of the Home's motion tile and the width of its axis name.
  static double get motionBar => 6.r;
  static double get axisName => 20.w;
  static double get chartHeroPlot => 120.r;
  static double get thresholdDash => 4.r;
  static double get thresholdGap => 3.r;

  /// Vertical per-core bars.
  static double get barMeter => 84.r;
  static double get barMeterWidth => 24.r;

  /// The slim bars of the hardware list's CPU tile.
  static double get barMeterSlim => 14.r;
  static double get barMeterSlimHeight => 36.r;
  static double get barMeterMinFill => 4.r;

  /// Width of the text column of a core under or over its bar.
  static double get barMeterLabel => 30.w;

  /// Equaliser bars.
  static double get equalizer => 48.r;
  static double get equalizerBar => 6.r;

  /// Hero card: minimum height, LIVE pill and the value box.
  static double get heroMin => 120.r;
  static double get livePill => 18.r;
  static double get liveDot => 6.r;

  /// Status pill and chip heights.
  static double get statusPill => 22.r;
  static double get chipHeight => 26.r;
  static double get sectionTab => 34.r;

  /// Dot before a metric tile's label.
  static double get tileDot => 8.r;

  /// The battery drawing of the Battery hero: body, terminal and wall.
  static double get batteryWidth => 70.r;
  static double get batteryHeight => 126.r;
  static double get batteryTerminalWidth => 26.r;
  static double get batteryTerminalHeight => 7.r;
  static const double batteryWall = 2;
  static double get batteryInset => 7.r;

  /// The phone drawn on the Display page: its width and tallest height.
  static double get phoneWidth => 124.r;
  static double get phoneMaxHeight => 242.r;
  static double get phoneBezel => 8.r;

  /// The screen of the phone drawn on the device tab.
  static double get phoneIllustrationWidth => 64.r;
  static double get phoneIllustrationHeight => 130.r;

  /// The four bars of a signal meter: the width, the shortest and the
  /// growth of each next one; and the plot of the Wi-Fi history.
  static double get signalBarWidth => 8.r;
  static double get signalBarShort => 10.r;
  static double get signalBarStep => 6.r;
  static double get signalChart => 70.r;

  /// The icon square of a radio tile and the dot in it.
  static double get radioIcon => 36.r;
  static double get radioDot => 11.r;
  static double get radioGlyph => 20.r;

  /// The donut of the Apps tab.
  static double get donutApps => 150.r;
  static double get donutAppsStroke => 20.r;

  /// The megapixel badge of a camera lens and the tint square of a sensor.
  static double get lensBadge => 64.r;
  static double get sensorIcon => 40.r;
  static double get sensorDot => 12.r;

  /// The widest a sensor's current reading gets before it wraps.
  static double get sensorReading => 84.w;

  /// One day of the weekly uptime card: the bar, its track and the column.
  static double get uptimeBar => 18.w;
  static double get uptimeTrack => 56.r;
  static double get uptimeColumn => 24.w;

  static double get iconInline => 12.r;
  static double get iconChip => 15.r;
  static double get iconField => 17.r;
  static double get iconTopBar => 20.r;

  /// The round back button of a detail screen.
  static double get backCircle => 38.r;
  static double get icon => 22.r;
}

/// Opacity tokens.
abstract final class AppOpacity {
  /// Tint of a colour laid over a tinted fill while it is pressed ("pressed
  /// darkens by 8%", design system section 22).
  static const double pressedTint = .08;

  /// How much an unavailable row fades (the tests list, frame 36).
  static const double disabledRow = .5;

  /// The primary fill under each finger of the multitouch test (frame 40).
  static const double testFinger = .22;

  /// Top of the fade under an area chart line.
  static const double areaTop = .25;
}

/// Motion tokens.
abstract final class AppDurations {
  static const Duration sheet = Duration(milliseconds: 220);
  static const Duration dialog = Duration(milliseconds: 200);
  static const Duration toast = Duration(milliseconds: 200);
  static const Duration accordion = Duration(milliseconds: 160);
  static const Duration toggle = Duration(milliseconds: 180);

  /// Minimum time the splash stays up so the mark is seen, not flashed.
  static const Duration splash = Duration(milliseconds: 1200);

  /// One sweep of the skeleton shimmer, looped.
  /// Fill animation of a ring, a bar or a gauge.
  static const Duration gauge = Duration(milliseconds: 600);

  static const Duration shimmer = Duration(milliseconds: 1200);

  /// How long a toast stays on screen. Error toasts stay until dismissed.
  static const Duration toastVisible = Duration(seconds: 4);

  static const Curve sheetCurve = Cubic(.22, .75, .3, 1);
}

/// Elevation tokens. In light mode depth is a shadow; in dark mode shadows
/// give no contrast, so every level is empty and depth comes from the
/// surface colours (`card` → `field` → `raised`).
@immutable
class AppShadows extends ThemeExtension<AppShadows> {
  const AppShadows({
    required this.elev1,
    required this.elev2,
    required this.elev3,
    required this.elev4,
  });

  /// Card: separates from the background without suggesting float.
  final List<BoxShadow> elev1;

  /// Primary button / FAB: invites the tap.
  final List<BoxShadow> elev2;

  /// Popover, menu, drawer.
  final List<BoxShadow> elev3;

  /// Modal dialog and sheet.
  final List<BoxShadow> elev4;

  static const light = AppShadows(
    elev1: [
      BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x0A101E36)),
    ],
    elev2: [
      BoxShadow(offset: Offset(0, 8), blurRadius: 20, color: Color(0x3D004AC6)),
    ],
    elev3: [
      BoxShadow(
        offset: Offset(0, 14),
        blurRadius: 30,
        color: Color(0x26101E36),
      ),
    ],
    elev4: [
      BoxShadow(
        offset: Offset(0, 20),
        blurRadius: 44,
        color: Color(0x3D101E36),
      ),
    ],
  );

  static const dark = AppShadows(elev1: [], elev2: [], elev3: [], elev4: []);

  @override
  AppShadows copyWith({
    List<BoxShadow>? elev1,
    List<BoxShadow>? elev2,
    List<BoxShadow>? elev3,
    List<BoxShadow>? elev4,
  }) => AppShadows(
    elev1: elev1 ?? this.elev1,
    elev2: elev2 ?? this.elev2,
    elev3: elev3 ?? this.elev3,
    elev4: elev4 ?? this.elev4,
  );

  @override
  AppShadows lerp(covariant AppShadows? other, double t) =>
      other == null || t < .5 ? this : other;
}
