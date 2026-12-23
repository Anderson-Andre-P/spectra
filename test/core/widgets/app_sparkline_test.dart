import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_sparkline.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('draws the line in the accent', (tester, dark) async {
    await pumpApp(
      tester,
      const AppSparkline(points: [1, 3, 2, 5], accent: AppAccent.green),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    final painter =
        tester.widget<CustomPaint>(find.byKey(AppSparkline.paintKey)).painter!
            as SparklinePainter;
    expect(painter.color, colors.accent(AppAccent.green));
    expect(
      find.byKey(AppSparkline.paintKey),
      paints
        ..circle()
        ..path(),
    );
  });

  testWidgets('gaps break the line and an empty series paints nothing', (
    tester,
  ) async {
    await pumpApp(tester, const AppSparkline(points: [1, null, 3]));
    // Two lone readings: two dots.
    expect(
      find.byKey(AppSparkline.paintKey),
      paints
        ..circle()
        ..circle(),
    );
    await pumpApp(tester, const AppSparkline(points: [null, null]));
    expect(find.byKey(AppSparkline.paintKey), paintsNothing);
  });

  testWidgets('a flat series does not divide by zero', (tester) async {
    await pumpApp(tester, const AppSparkline(points: [2, 2, 2]));
    expect(tester.takeException(), isNull);
  });
}
