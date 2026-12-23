import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_donut_chart.dart';

import '../../helpers/pump_app.dart';

DonutPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(AppDonutChart.paintKey)).painter!
        as DonutPainter;

void main() {
  testBothThemes('colours each slice and shows the centre', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const AppDonutChart(
        total: 100,
        segments: [
          AppSegment(value: 40, accent: AppAccent.indigo),
          AppSegment(value: 20, accent: AppAccent.amber),
        ],
        center: Text('60%'),
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    final p = _painter(tester);
    expect(find.text('60%'), findsOneWidget);
    expect(p.shares, [.4, .2]);
    expect(p.rest, closeTo(.4, 1e-9));
    expect(p.colors, [
      colors.accent(AppAccent.indigo),
      colors.accent(AppAccent.amber),
    ]);
    expect(
      find.byKey(AppDonutChart.paintKey),
      paints
        ..arc()
        ..arc()
        ..arc(),
    );
  });

  testWidgets('with no segments it paints only the track', (tester) async {
    await pumpApp(tester, const AppDonutChart(segments: []));
    expect(find.byKey(AppDonutChart.paintKey), paints..arc());
  });

  testWidgets('a single full slice has no gap and one arc', (tester) async {
    await pumpApp(
      tester,
      const AppDonutChart(
        segments: [AppSegment(value: 5, accent: AppAccent.green)],
      ),
    );
    expect(find.byKey(AppDonutChart.paintKey), paints..arc());
  });
}
