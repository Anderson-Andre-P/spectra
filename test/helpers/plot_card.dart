import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/widgets/app_plot_card.dart';

/// The colour of each line drawn by the [AppPlotCard] found by [card], in
/// series order, without repeats; none while a notice covers the plot.
List<Color> plotLines(WidgetTester tester, Finder card) {
  final lines = find.descendant(
    of: card,
    matching: find.byKey(AppPlotCard.linesKey),
  );
  if (lines.evaluate().isEmpty) return const [];
  return [
    for (final bar in tester.widget<LineChart>(lines).data.lineBarsData)
      bar.color,
  ].whereType<Color>().toSet().toList();
}

/// Whether the [AppPlotCard] found by [card] fills the area under its line.
bool plotFilled(WidgetTester tester, Finder card) => find
    .descendant(of: card, matching: find.byKey(AppPlotCard.areaKey))
    .evaluate()
    .isNotEmpty;
