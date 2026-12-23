import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_chart_card.dart';
import '../../../../core/widgets/app_plot_card.dart';
import '../device_strings.dart';

/// How much time a detail chart covers: the history the bloc keeps.
enum DetailChartWindow {
  minute('60 s'),
  tenMinutes('10 min');

  const DetailChartWindow(this.label);

  /// The span in the same words in every language, for a plot's title:
  /// `USO · 10 MIN`.
  final String label;

  /// [title] with the span after it.
  String titled(String title) => '$title · $label';
}

/// The plot card of a detail screen: one series of [history] (oldest
/// first) over three hairlines, the unit at the end of the title row and the
/// "mín. … · máx. …" caption, taken from the history itself, under the plot.
class DetailChartCard extends StatelessWidget {
  const DetailChartCard({
    super.key,
    required this.title,
    required this.current,
    required this.unit,
    required this.history,
    required this.window,
    this.minY,
    this.maxY,
    this.unavailableLabel,
    this.accent,
    this.fill = AppChartFill.first,
  });

  final String title;
  final double? current;

  /// Unit of every figure: "%" or "°C".
  final String unit;
  final List<double> history;
  final DetailChartWindow window;
  final double? minY;
  final double? maxY;

  /// In place of the plot when the phone never gives this reading; the
  /// screen reader then hears the title and this label.
  final String? unavailableLabel;

  /// Colours the line from the accent palette instead of the blue.
  final AppAccent? accent;

  /// Whether the area under the line is filled (any fill but none).
  final AppChartFill fill;

  static String _figure(double v, String unit) =>
      '${formatDecimal(v, digits: 0)} $unit';

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    final now = current;
    final finite = history.where((v) => v.isFinite);
    final windowLabel = switch (window) {
      DetailChartWindow.minute => s.windowMinute,
      DetailChartWindow.tenMinutes => s.windowTenMinutes,
    };
    final caption = finite.isEmpty
        ? windowLabel
        : s.chartCaption(
            _figure(finite.reduce(math.min), unit),
            _figure(finite.reduce(math.max), unit),
            windowLabel,
          );
    final value = now == null
        ? DeviceStrings.unavailable
        : formatDecimal(now, digits: 0);
    return AppPlotCard(
      title: window.titled(title),
      trailing: AppPlotCard.unit(context, unit),
      series: [AppChartSeries(points: history, accent: accent)],
      fill: fill != AppChartFill.none,
      semanticLabel: switch (unavailableLabel) {
        final notice? => [title, notice].join(', '),
        null => s.chartSemantics(
          title,
          now == null ? value : _figure(now, unit),
          caption,
        ),
      },
      notice:
          unavailableLabel ?? (history.length < 2 ? s.collectingData : null),
      minY: minY,
      maxY: maxY,
      footer: Text(
        caption,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.chartCaption.copyWith(color: c.textMuted),
      ),
    );
  }
}
