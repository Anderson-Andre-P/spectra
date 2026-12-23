import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_chart_card.dart';
import '../device_strings.dart';

/// How much time a detail chart covers: the history the bloc keeps.
enum DetailChartWindow { minute, tenMinutes }

/// The full-width chart card of a detail screen: one series of [history]
/// (oldest first) under the current reading, with the "mín. … · máx. …"
/// caption taken from the history itself.
class DetailChartCard extends StatelessWidget {
  const DetailChartCard({
    super.key,
    required this.title,
    required this.icon,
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
  final IconData icon;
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

  /// Which series fill the area under their line.
  final AppChartFill fill;

  static String _figure(double v, String unit) =>
      '${formatDecimal(v, digits: 0)} $unit';

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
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
    return AppChartCard(
      title: title,
      icon: icon,
      value: value,
      unit: now == null ? null : unit,
      caption: caption,
      series: [AppChartSeries(points: history, accent: accent)],
      fill: fill,
      semanticLabel: switch (unavailableLabel) {
        final notice? => [title, notice].join(', '),
        null => s.chartSemantics(
          title,
          now == null ? value : _figure(now, unit),
          caption,
        ),
      },
      size: AppChartSize.full,
      collectingLabel:
          unavailableLabel ?? (history.length < 2 ? s.collectingData : null),
      minY: minY,
      maxY: maxY,
      startLabel: switch (window) {
        DetailChartWindow.minute => s.axisMinute,
        DetailChartWindow.tenMinutes => s.axisTenMinutes,
      },
      endLabel: s.axisNow,
    );
  }
}
