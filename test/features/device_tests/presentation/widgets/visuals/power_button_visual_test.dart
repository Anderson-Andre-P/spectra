import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/power_button_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows the key idle and pressed', (t, dark) async {
    for (final pressed in [false, true]) {
      await pumpApp(
        t,
        PowerButtonVisual(pressed: pressed, semanticsLabel: 'Power'),
        dark: dark,
      );
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Power'), findsOneWidget);
      final key = t.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).last,
      );
      expect(
        (key.decoration! as BoxDecoration).boxShadow,
        pressed ? isNotEmpty : isEmpty,
      );
    }
  });
}
