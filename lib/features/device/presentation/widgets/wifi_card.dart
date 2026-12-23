import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_signal_bars.dart';

/// The Wi-Fi card of the network tab: the caps [title] over the network's
/// [name] (and its signal [quality]), the signal bars at [level] on the
/// right, the plot of the recent signal when [history] has two readings or
/// more, then a chip per entry of [chips] and the optional [action].
class WifiCard extends StatelessWidget {
  const WifiCard({
    super.key,
    required this.title,
    required this.name,
    this.quality,
    this.level = 0,
    this.levelLabel,
    this.history = const [],
    this.chips = const [],
    this.action,
  });

  final String title;
  final String name;
  final String? quality;

  /// Lit signal bars, 0 to 4.
  final int level;

  /// What a screen reader says for the signal bars ("Excellent").
  final String? levelLabel;

  /// The signal in dBm, oldest first.
  final List<double> history;
  final List<AppChip> chips;
  final Widget? action;

  static const chartKey = ValueKey('wifi-card-chart');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final quality = this.quality;
    final action = this.action;
    return AppCard(
      radius: AppRadius.brX2l,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.tileLabel.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(color: c.textPrimary),
                    ),
                    if (quality != null)
                      Text(
                        quality,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.chartCaption.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.md),
              AppSignalBars(level: level, semanticLabel: levelLabel),
            ],
          ),
          ?action,
          if (history.length >= 2) ...[
            SizedBox(height: AppSpacing.mdPlus),
            SizedBox(
              height: AppSizes.signalChart,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const _Grid(),
                  _Plot(key: chartKey, history: history),
                ],
              ),
            ),
          ],
          if (chips.isNotEmpty) ...[
            SizedBox(height: AppSpacing.mdPlus),
            AppChipWrap(chips: chips),
          ],
        ],
      ),
    );
  }
}

/// The signal as an area line over three hairlines, scaled to its own range.
class _Plot extends StatelessWidget {
  const _Plot({super.key, required this.history});

  final List<double> history;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = c.accent(AppAccent.blue);
    final lo = history.reduce((a, b) => a < b ? a : b);
    final hi = history.reduce((a, b) => a > b ? a : b);
    final pad = hi - lo < 6 ? 3.0 : (hi - lo) * .15;
    return LineChart(
      duration: Duration.zero,
      LineChartData(
        minX: 0,
        maxX: (history.length - 1).toDouble(),
        minY: lo - pad,
        maxY: hi + pad,
        clipData: const FlClipData.all(),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        gridData: const FlGridData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final (i, v) in history.indexed) FlSpot(i.toDouble(), v),
            ],
            color: color,
            barWidth: AppSizes.chartStroke,
            isCurved: true,
            preventCurveOverShooting: true,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: AppOpacity.areaTop),
                  color.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three hairlines, the first and last inset from the plot's edges.
class _Grid extends StatelessWidget {
  const _Grid();

  @override
  Widget build(BuildContext context) {
    final line = Divider(
      height: AppSizes.hairline,
      thickness: AppSizes.hairline,
      color: context.colors.grid,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [line, line, line],
      ),
    );
  }
}
