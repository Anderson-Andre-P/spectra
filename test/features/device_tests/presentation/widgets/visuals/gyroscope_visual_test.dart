import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/gyroscope_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('spins the markers only while the phone turns', (
    t,
    dark,
  ) async {
    Widget visual(double z) =>
        GyroscopeVisual(rateX: 0, rateY: 0, rateZ: z, semanticsLabel: 'Gyro');
    await pumpApp(t, visual(0), dark: dark);
    expect(find.bySemanticsLabel('Gyro'), findsOneWidget);
    expect(t.hasRunningAnimations, isFalse);
    await pumpApp(t, visual(2), dark: dark);
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(t.hasRunningAnimations, isTrue);
    await pumpApp(t, visual(0), dark: dark);
    expect(t.hasRunningAnimations, isFalse);
  });
}
