import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/widgets/app_dot_legend.dart';
import 'package:spectra/core/widgets/app_level_slider.dart';
import 'package:spectra/core/widgets/app_row_divider.dart';
import 'package:spectra/core/theme/app_colors.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('the slider fills to the value and puts the knob at its end', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(width: 200, child: AppLevelSlider(value: .5)),
      dark: dark,
    );
    final fill = tester.getSize(find.byKey(AppLevelSlider.fillKey));
    expect(fill.width, closeTo(100, .01));
    final knob = tester.getCenter(find.byKey(AppLevelSlider.knobKey));
    final left = tester.getTopLeft(find.byType(AppLevelSlider)).dx;
    expect(knob.dx - left, closeTo(100, .01));
  });

  testBothThemes('the slider clamps a value out of range', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(width: 200, child: AppLevelSlider(value: 3)),
      dark: dark,
    );
    expect(
      tester.getSize(find.byKey(AppLevelSlider.fillKey)).width,
      closeTo(200, .01),
    );
  });

  testBothThemes('the legend shows each label', (tester, dark) async {
    await pumpApp(
      tester,
      const AppDotLegend(
        entries: [(AppAccent.amber, 'Discharge'), (AppAccent.green, 'Charge')],
      ),
      dark: dark,
    );
    expect(find.text('Discharge'), findsOneWidget);
    expect(find.text('Charge'), findsOneWidget);
  });

  testBothThemes('the row divider is a hairline', (tester, dark) async {
    await pumpApp(
      tester,
      const SizedBox(width: 100, child: AppRowDivider()),
      dark: dark,
    );
    expect(tester.getSize(find.byType(AppRowDivider)).height, 1);
  });
}
