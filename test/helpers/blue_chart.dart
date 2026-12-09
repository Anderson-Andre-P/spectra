import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';

/// Checks that the [AppChartCard] found by [card] is drawn the way every
/// chart of the app is: a solid primary badge with a white icon, the first
/// line in [AppColors.primary] over a [AppColors.primarySubtle] area and any
/// other line in [AppColors.chartSecondary]. Returns the line colours, first
/// series first; none while the card is collecting and has no plot.
List<Color> expectBlueChart(
  WidgetTester tester,
  Finder card, {
  required bool dark,
}) {
  final c = dark ? AppColors.dark : AppColors.light;
  final badge = tester.widget<AppIconBox>(
    find.descendant(of: card, matching: find.byType(AppIconBox)),
  );
  expect(badge.solid, isTrue);
  expect(badge.tone, AppTone.primary);
  final glyph = tester.widget<Icon>(
    find.descendant(
      of: find.descendant(of: card, matching: find.byType(AppIconBox)),
      matching: find.byType(Icon),
    ),
  );
  expect(glyph.color, c.onPrimary);

  final plotted = find.descendant(
    of: card,
    matching: find.byKey(AppChartCard.linesKey),
  );
  if (plotted.evaluate().isEmpty) return const [];
  LineChartData chart(Key key) => tester
      .widget<LineChart>(find.descendant(of: card, matching: find.byKey(key)))
      .data;
  final lines = [
    for (final bar in chart(AppChartCard.linesKey).lineBarsData) bar.color,
  ].whereType<Color>().toSet().toList();
  expect(lines, isNotEmpty);
  expect(lines.first, c.primary);
  expect(lines.skip(1), everyElement(c.chartSecondary));
  for (final area in chart(AppChartCard.areaKey).lineBarsData) {
    expect(area.belowBarData.color, c.primarySubtle);
  }
  return lines;
}
