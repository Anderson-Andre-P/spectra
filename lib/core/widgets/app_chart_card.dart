import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';
import 'app_icon_box.dart';

export 'app_tone.dart';

/// Width of a [AppChartCard]: one column of the two-column grid, or the
/// whole row.
enum AppChartSize { half, full }

/// Blue of an [AppChartSeries]: every chart is drawn in the primary blue;
/// a second line on the same card takes the lighter one.
enum AppChartShade { primary, secondary }

/// One line of an [AppChartCard]: readings oldest first, one per time slot;
/// `null` is a slot with no reading, which breaks the line instead of
/// drawing a zero.
@immutable
class AppChartSeries {
  const AppChartSeries({
    required this.points,
    this.shade = AppChartShade.primary,
    this.legend,
  });

  final List<double?> points;
  final AppChartShade shade;

  /// Name in the legend row, shown when the card has two or more series.
  final String? legend;
}

/// Colour of a line of [shade].
Color _lineColor(AppColors c, AppChartShade shade) => switch (shade) {
  AppChartShade.primary => c.primary,
  AppChartShade.secondary => c.chartSecondary,
};

/// The "Cartão de gráfico", always blue: a solid primary badge with a white
/// icon and the [title] in caps,
/// the current [value] with its [unit], a [caption] ("mín. … · máx. …") and
/// a plot of [series] over three grid lines, with the legend (two or more
/// series) and the axis ends ([startLabel], [endLabel]) below it.
///
/// The first series also fills the area under its line. The scale is fixed
/// by [minY] / [maxY] when given (a percentage), otherwise it follows the
/// data. While [collectingLabel] is set it replaces the plot.
///
/// A reading that is not a time series (storage) gives a [body] instead of
/// [series]: it sits where the plot goes, under the same header, reading and
/// caption, and has no legend. A [compact] card (half the height, two
/// stacked in one grid cell) puts the [body] beside a smaller reading and
/// the caption under them. A screen reader hears [semanticLabel] only;
/// with [onTap] the card is a button.
class AppChartCard extends StatelessWidget {
  const AppChartCard({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    this.unit,
    this.caption,
    this.series = const [],
    this.body,
    required this.semanticLabel,
    this.size = AppChartSize.half,
    this.collectingLabel,
    this.minY,
    this.maxY,
    this.onTap,
    this.startLabel,
    this.endLabel,
    this.compact = false,
  }) : assert(!compact || body != null, 'A compact card shows a body.');

  final String title;
  final IconData icon;
  final String value;
  final String? unit;

  /// Line under the reading; none when `null`.
  final String? caption;
  final List<AppChartSeries> series;

  /// Replaces the plot (and [series]) with any content, e.g. a usage bar.
  final Widget? body;
  final String semanticLabel;
  final AppChartSize size;
  final String? collectingLabel;
  final double? minY;
  final double? maxY;
  final VoidCallback? onTap;

  /// Ends of the time axis under the plot ("−5 min", "agora"); no axis row
  /// when both are `null`.
  final String? startLabel;
  final String? endLabel;

  /// The half-height layout: header, then the reading with the [body]
  /// beside it, then the caption; no plot, legend or axis.
  final bool compact;

  static const plotKey = ValueKey('app-chart-card-plot');
  static const legendKey = ValueKey('app-chart-card-legend');
  static const axisKey = ValueKey('app-chart-card-axis');
  static const areaKey = ValueKey('app-chart-card-area');
  static const gridKey = ValueKey('app-chart-card-grid');
  static const linesKey = ValueKey('app-chart-card-lines');
  static const bodyKey = ValueKey('app-chart-card-body');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gap = SizedBox(height: AppSpacing.xsPlus);
    final legend = [
      for (final s in series)
        if (s.legend case final name?) (name, _lineColor(c, s.shade)),
    ];
    final start = startLabel;
    final end = endLabel;
    final collecting = collectingLabel;
    final caption = this.caption;
    final body = this.body;
    final card = AppCard(
      onTap: onTap,
      // The frame's 12 sits inside the 1px border.
      padding: EdgeInsets.all(AppSpacing.md + AppSizes.hairline),
      child: compact && body != null
          ? _Compact(
              header: _Header(icon: icon, title: title),
              reading: _Reading(value: value, unit: unit, compact: true),
              body: KeyedSubtree(key: bodyKey, child: body),
              caption: caption,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _Header(icon: icon, title: title),
                gap,
                _Reading(value: value, unit: unit),
                if (caption != null) ...[
                  gap,
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.chartCaption.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
                gap,
                if (body != null)
                  KeyedSubtree(key: bodyKey, child: body)
                else
                  SizedBox(
                    key: plotKey,
                    height: AppSizes.chartPlot,
                    child: collecting == null
                        ? _Plot(series: series, minY: minY, maxY: maxY)
                        : _Collecting(label: collecting),
                  ),
                if (body == null && legend.length > 1) ...[
                  gap,
                  _Legend(key: legendKey, legend),
                ],
                if (start != null || end != null) ...[
                  gap,
                  _Axis(key: axisKey, start: start, end: end),
                ],
              ],
            ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: switch (size) {
        AppChartSize.full => SizedBox(width: double.infinity, child: card),
        AppChartSize.half => card,
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppIconBox(
        icon: icon,
        tone: AppTone.primary,
        solid: true,
        size: AppSizes.statBadge,
        iconSize: AppSizes.statBadgeIcon,
        borderRadius: AppRadius.brBadge,
      ),
      SizedBox(width: AppSpacing.sm),
      // A title longer than the room ("ARMAZENAMENTO" on a half card)
      // shrinks to stay on one line, whole, instead of being cut.
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            title.toUpperCase(),
            maxLines: 1,
            style: AppTypography.chartTitle.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ),
      ),
    ],
  );
}

/// The compact layout: header, the reading beside the body, the caption.
class _Compact extends StatelessWidget {
  const _Compact({
    required this.header,
    required this.reading,
    required this.body,
    required this.caption,
  });

  final Widget header;
  final Widget reading;
  final Widget body;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: AppSpacing.xs);
    final caption = this.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        gap,
        Row(
          children: [
            // The reading takes what it needs, up to a cap past which it
            // shrinks; the body takes the rest.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: AppSizes.chartCompactReading,
              ),
              child: reading,
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(child: body),
          ],
        ),
        if (caption != null) ...[
          gap,
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.chartCaption.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading({
    required this.value,
    required this.unit,
    this.compact = false,
  });

  final String value;
  final String? unit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final unit = this.unit;
    // A long reading or a large text scale shrinks the line, never
    // overflows the card.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            value,
            style:
                (compact
                        ? AppTypography.chartValueCompact
                        : AppTypography.chartValue)
                    .copyWith(color: c.textPrimary),
          ),
          if (unit != null) ...[
            SizedBox(width: AppSpacing.xs),
            Text(
              unit,
              style: AppTypography.chartUnit.copyWith(color: c.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Three hairlines across the plot: the top (inset like the frame), the
/// middle and the bottom. [middle] is off while collecting.
class _Grid extends StatelessWidget {
  const _Grid({super.key, this.middle = true});

  final bool middle;

  @override
  Widget build(BuildContext context) {
    final line = ColoredBox(
      color: context.colors.border,
      child: const SizedBox(height: AppSizes.hairline, width: double.infinity),
    );
    return Stack(
      children: [
        Positioned(left: 0, right: 0, top: AppSpacing.xxs, child: line),
        // At half the plot, as the frame (28 of 56), not centred (27.5).
        if (middle)
          Positioned(
            left: 0,
            right: 0,
            top: AppSizes.chartPlot / 2,
            child: line,
          ),
        Positioned(left: 0, right: 0, bottom: 0, child: line),
      ],
    );
  }
}

class _Collecting extends StatelessWidget {
  const _Collecting({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const _Grid(middle: false),
      Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.chartCaption.copyWith(
            color: context.colors.textMuted,
          ),
        ),
      ),
    ],
  );
}

class _Plot extends StatelessWidget {
  const _Plot({required this.series, required this.minY, required this.maxY});

  final List<AppChartSeries> series;
  final double? minY;
  final double? maxY;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (lo, hi) = _range();
    final slots = series.fold(
      0,
      (n, s) => s.points.length > n ? s.points.length : n,
    );
    LineChart chart(Key key, List<LineChartBarData> bars) => LineChart(
      key: key,
      duration: Duration.zero,
      LineChartData(
        minX: 0,
        maxX: slots > 1 ? (slots - 1).toDouble() : 1,
        minY: lo,
        maxY: hi,
        clipData: const FlClipData.all(),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: bars,
      ),
    );
    // Painted as the frame stacks it: the first series' area, the grid
    // over it, the lines on top.
    return Stack(
      fit: StackFit.expand,
      children: [
        chart(AppChartCard.areaKey, [
          if (series.firstOrNull case final first?)
            for (final segment in _segments(first.points)) _area(c, segment),
        ]),
        const _Grid(key: AppChartCard.gridKey),
        chart(AppChartCard.linesKey, [
          for (final s in series)
            for (final segment in _segments(s.points))
              _bar(_lineColor(c, s.shade), segment),
        ]),
      ],
    );
  }

  /// The fill under a run, without a stroke.
  LineChartBarData _area(AppColors c, List<FlSpot> spots) => LineChartBarData(
    spots: spots,
    color: Colors.transparent,
    barWidth: 0,
    isCurved: true,
    preventCurveOverShooting: true,
    dotData: const FlDotData(show: false),
    belowBarData: BarAreaData(show: true, color: c.primarySubtle),
  );

  LineChartBarData _bar(Color color, List<FlSpot> spots) {
    return LineChartBarData(
      spots: spots,
      color: color,
      barWidth: AppSizes.chartLine,
      isCurved: true,
      preventCurveOverShooting: true,
      isStrokeCapRound: true,
      isStrokeJoinRound: true,
      // A lone reading between gaps has no line to draw: show it as a dot.
      dotData: FlDotData(
        show: spots.length == 1,
        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
          radius: AppSizes.chartLine,
          color: color,
          strokeWidth: 0,
        ),
      ),
    );
  }

  /// Runs of consecutive readings; each `null` (or NaN / infinite value,
  /// which has no place on the axis) ends a run.
  static List<List<FlSpot>> _segments(List<double?> points) {
    final runs = <List<FlSpot>>[];
    var run = <FlSpot>[];
    for (final (i, y) in points.indexed) {
      if (y == null || !y.isFinite) {
        if (run.isNotEmpty) runs.add(run);
        run = [];
      } else {
        run.add(FlSpot(i.toDouble(), y));
      }
    }
    if (run.isNotEmpty) runs.add(run);
    return runs;
  }

  /// The fixed scale, or the data's own; a flat or empty plot still gets a
  /// non-empty range.
  (double, double) _range() {
    final values = [
      for (final s in series)
        for (final y in s.points)
          if (y != null && y.isFinite) y,
    ];
    var lo = minY ?? (values.isEmpty ? 0.0 : values.reduce(_min));
    var hi = maxY ?? (values.isEmpty ? 1.0 : values.reduce(_max));
    if (hi <= lo) {
      lo -= 1;
      hi += 1;
    }
    return (lo, hi);
  }

  static double _min(double a, double b) => a < b ? a : b;
  static double _max(double a, double b) => a > b ? a : b;
}

class _Legend extends StatelessWidget {
  const _Legend(this.entries, {super.key});

  final List<(String, Color)> entries;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.chartMicro.copyWith(
      color: context.colors.textMuted,
    );
    return Wrap(
      spacing: AppSpacing.smPlus,
      runSpacing: AppSpacing.xxs,
      children: [
        for (final (name, color) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: SizedBox.square(dimension: AppSizes.legendDot),
              ),
              SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _Axis extends StatelessWidget {
  const _Axis({super.key, required this.start, required this.end});

  final String? start;
  final String? end;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.chartMicro.copyWith(
      color: context.colors.textMuted,
    );
    final start = this.start;
    final end = this.end;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: start == null
              ? const SizedBox.shrink()
              : Text(
                  start,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
        ),
        if (end != null) Text(end, maxLines: 1, style: style),
      ],
    );
  }
}
