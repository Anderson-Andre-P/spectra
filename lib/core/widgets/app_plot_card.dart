import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';
import 'app_chart_card.dart';

/// The redesign's plot card: a caps [title] with a [trailing] unit or
/// reading at the end, an optional [header] (the big reading of the Home's
/// CPU card), then a plot of [series] over three hairlines, and an optional
/// [footer]. The first series fills its area when [fill] is set. The scale
/// is fixed by [minY] / [maxY] when given, otherwise it follows the data.
/// While [notice] is set it replaces the lines ("Collecting data…", "Not
/// available on this device"). A screen reader hears [semanticLabel] only;
/// with [onTap] the card is a button.
class AppPlotCard extends StatelessWidget {
  const AppPlotCard({
    super.key,
    required this.title,
    required this.series,
    required this.semanticLabel,
    this.trailing,
    this.header,
    this.footer,
    this.minY,
    this.maxY,
    this.fill = false,
    this.grid = true,
    this.notice,
    this.height,
    this.startLabel,
    this.endLabel,
    this.onTap,
  });

  final String title;
  final List<AppChartSeries> series;
  final String semanticLabel;

  /// At the end of the title row: a unit, a reading.
  final Widget? trailing;

  /// Between the title row and the plot.
  final Widget? header;

  /// Under the plot.
  final Widget? footer;
  final double? minY;
  final double? maxY;
  final bool fill;

  /// The three hairlines behind the lines; the Home's CPU card has none.
  final bool grid;
  final String? notice;

  /// Height of the plot; defaults to [AppSizes.chartTall].
  final double? height;

  /// Ends of the time axis under the plot; no axis row when both are `null`.
  final String? startLabel;
  final String? endLabel;
  final VoidCallback? onTap;

  static const plotKey = ValueKey('app-plot-card-plot');
  static const gridKey = ValueKey('app-plot-card-grid');
  static const areaKey = ValueKey('app-plot-card-area');
  static const linesKey = ValueKey('app-plot-card-lines');
  static const noticeKey = ValueKey('app-plot-card-notice');

  /// A unit in the muted caption style, for [trailing].
  static Widget unit(BuildContext context, String text) => Text(
    text,
    maxLines: 1,
    style: AppTypography.tileUnitSmall.copyWith(
      color: context.colors.textMuted,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final trailing = this.trailing;
    final header = this.header;
    final footer = this.footer;
    final start = startLabel;
    final end = endLabel;
    final gap = SizedBox(height: AppSpacing.md);
    final plot = SizedBox(
      key: plotKey,
      height: height ?? AppSizes.chartTall,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (grid) _Grid(key: gridKey, middle: notice == null),
          if (notice case final text?)
            Center(
              child: Text(
                text,
                key: noticeKey,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.chartCaption.copyWith(color: c.textMuted),
              ),
            )
          else
            _Lines(
              series: series,
              minY: minY,
              maxY: maxY,
              fill: fill,
              height: height ?? AppSizes.chartTall,
            ),
        ],
      ),
    );
    final card = AppCard(
      onTap: onTap,
      radius: AppRadius.brX2l,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tileLabel.copyWith(color: c.textMuted),
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: AppSpacing.sm),
                trailing,
              ],
            ],
          ),
          if (header != null) ...[gap, header],
          gap,
          plot,
          if (start != null || end != null) ...[
            SizedBox(height: AppSpacing.xsPlus),
            Row(
              children: [
                Expanded(
                  child: Text(
                    start ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.chartMicro.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ),
                if (end != null)
                  Text(
                    end,
                    maxLines: 1,
                    style: AppTypography.chartMicro.copyWith(
                      color: c.textMuted,
                    ),
                  ),
              ],
            ),
          ],
          if (footer != null) ...[gap, footer],
        ],
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: card,
    );
  }
}

/// Three hairlines across the plot, [AppSpacing.sm] in from the top and
/// the bottom.
class _Grid extends StatelessWidget {
  const _Grid({super.key, required this.middle});

  /// Off while a notice sits in the middle of the plot.
  final bool middle;

  @override
  Widget build(BuildContext context) {
    final line = ColoredBox(
      color: context.colors.border,
      child: const SizedBox(height: AppSizes.hairline, width: double.infinity),
    );
    return Column(
      children: [
        SizedBox(height: AppSpacing.sm),
        line,
        const Spacer(),
        if (middle) ...[line, const Spacer()],
        line,
        SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines({
    required this.series,
    required this.minY,
    required this.maxY,
    required this.fill,
    required this.height,
  });

  final List<AppChartSeries> series;
  final double? minY;
  final double? maxY;
  final bool fill;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final slots = series.fold(
      0,
      (n, s) => s.points.length > n ? s.points.length : n,
    );
    final (lo, hi) = _range();
    // The lines stay [AppSpacing.xsPlus] inside the plot, top and bottom.
    final inset =
        AppSpacing.xsPlus /
        height *
        (hi - lo) /
        (1 - 2 * AppSpacing.xsPlus / height);
    LineChart chart(Key key, List<LineChartBarData> bars) => LineChart(
      key: key,
      duration: Duration.zero,
      LineChartData(
        minX: 0,
        maxX: slots > 1 ? (slots - 1).toDouble() : 1,
        minY: lo - inset,
        maxY: hi + inset,
        clipData: const FlClipData.none(),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: bars,
      ),
    );
    Color colorOf(AppChartSeries s) => switch ((s.accent, s.shade)) {
      (final accent?, _) => c.accent(accent),
      (_, AppChartShade.primary) => c.primary,
      (_, AppChartShade.secondary) => c.chartSecondary,
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        if (fill && series.isNotEmpty)
          chart(AppPlotCard.areaKey, [
            for (final run in _runs(series.first.points))
              LineChartBarData(
                spots: run,
                color: Colors.transparent,
                barWidth: 0,
                isCurved: !series.first.stepped,
                isStepLineChart: series.first.stepped,
                preventCurveOverShooting: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colorOf(series.first)
                          .withValues(alpha: AppOpacity.areaTop),
                      colorOf(series.first).withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
          ]),
        chart(AppPlotCard.linesKey, [
          for (final s in series)
            for (final run in _runs(s.points))
              LineChartBarData(
                spots: run,
                color: colorOf(s),
                barWidth: AppSizes.chartStroke,
                isCurved: !s.stepped,
                isStepLineChart: s.stepped,
                preventCurveOverShooting: true,
                isStrokeCapRound: true,
                isStrokeJoinRound: true,
                dotData: FlDotData(
                  show: run.length == 1,
                  getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                    radius: AppSizes.chartStroke,
                    color: colorOf(s),
                    strokeWidth: 0,
                  ),
                ),
              ),
        ]),
      ],
    );
  }

  static List<List<FlSpot>> _runs(List<double?> points) {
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

  (double, double) _range() {
    final values = [
      for (final s in series)
        for (final y in s.points)
          if (y != null && y.isFinite) y,
    ];
    var lo =
        minY ?? (values.isEmpty ? 0.0 : values.reduce((a, b) => a < b ? a : b));
    var hi =
        maxY ?? (values.isEmpty ? 1.0 : values.reduce((a, b) => a > b ? a : b));
    if (hi <= lo) {
      lo -= 1;
      hi += 1;
    }
    return (lo, hi);
  }
}
