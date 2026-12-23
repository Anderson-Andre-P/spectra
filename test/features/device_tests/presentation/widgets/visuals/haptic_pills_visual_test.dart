import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/haptic_pills_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('fills the selected pill and reports taps', (t, dark) async {
    int? tapped;
    await pumpApp(
      t,
      HapticPillsVisual(
        labels: const ['Tick', 'Light', 'Medium'],
        selected: 2,
        onSelected: (i) => tapped = i,
      ),
      dark: dark,
    );
    await t.pumpAndSettle();
    final fills = t
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((w) => (w.decoration! as BoxDecoration).color)
        .toList();
    expect(fills[0], fills[1]);
    expect(fills[2], isNot(fills[0]));
    await t.tap(find.text('Light'));
    expect(tapped, 1);
  });

  testWidgets('pills are inert without a callback', (t) async {
    await pumpApp(t, const HapticPillsVisual(labels: ['Tick'], selected: null));
    await t.tap(find.text('Tick'));
  });
}
