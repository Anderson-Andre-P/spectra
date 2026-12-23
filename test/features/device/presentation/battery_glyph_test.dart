import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/presentation/widgets/battery_glyph.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testBothThemes('the battery fills to its level', (tester, dark) async {
    await pumpApp(tester, const BatteryGlyph(level: 82), dark: dark);
    final fill = tester.widget<FractionallySizedBox>(
      find.byKey(BatteryGlyph.fillKey),
    );
    expect(fill.heightFactor, closeTo(.82, .001));
  });

  testBothThemes('a level out of range is clamped, none is empty', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, const BatteryGlyph(level: 140), dark: dark);
    expect(
      tester
          .widget<FractionallySizedBox>(find.byKey(BatteryGlyph.fillKey))
          .heightFactor,
      1,
    );
    await pumpApp(tester, const BatteryGlyph(level: null), dark: dark);
    expect(
      tester
          .widget<FractionallySizedBox>(find.byKey(BatteryGlyph.fillKey))
          .heightFactor,
      0,
    );
  });
}
