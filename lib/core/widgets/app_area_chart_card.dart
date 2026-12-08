import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_card.dart';
import 'app_tone.dart';

/// A card with a title in caps, the current value in the [tone] colour and a
/// filled line of [values] (oldest first). The scale is fixed by [minY] /
/// [maxY] when given (a percentage), otherwise it follows the data.
class AppAreaChartCard extends StatelessWidget {
  const AppAreaChartCard({
    super.key,
    required this.title,
    required this.valueLabel,
    required this.values,
    this.tone = AppTone.primary,
    this.minY,
    this.maxY,
  });

  final String title;
  final String valueLabel;
  final List<double> values;
  final AppTone tone;
  final double? minY;
  final double? maxY;

  static const gridLines = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = c.toneForeground(tone);
    final spots = [
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: AppTypography.overline.copyWith(color: c.textMuted),
                ),
              ),
              Text(
                valueLabel,
                style: AppTypography.captionBold.copyWith(color: color),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          SizedBox(
            height: AppSizes.areaChart,
            child: ExcludeSemantics(
              child: LineChart(
                duration: Duration.zero,
                LineChartData(
                  minY: minY,
                  maxY: maxY,
                  minX: 0,
                  maxX: spots.length > 1 ? (spots.length - 1).toDouble() : 1,
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineTouchData: const LineTouchData(enabled: false),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: _interval,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: c.border, strokeWidth: 1),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      color: color,
                      barWidth: AppSizes.chartStroke,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: c.toneBackground(tone),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double? get _interval {
    final (lo, hi) = (minY, maxY);
    return lo != null && hi != null && hi > lo ? (hi - lo) / gridLines : null;
  }
}
