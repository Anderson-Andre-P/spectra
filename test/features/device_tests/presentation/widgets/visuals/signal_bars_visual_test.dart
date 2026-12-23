import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/signal_bars_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('draws five bars, the reading and the detail', (
    t,
    dark,
  ) async {
    await pumpApp(
      t,
      const SignalBarsVisual(
        level: 4,
        reading: '-84 dBm',
        detail: '5G NSA',
        semanticsLabel: 'SIM',
      ),
      dark: dark,
    );
    await t.pumpAndSettle();
    expect(find.byType(AnimatedContainer), findsNWidgets(5));
    expect(find.text('-84 dBm'), findsOneWidget);
    expect(find.text('5G NSA'), findsOneWidget);
    expect(find.bySemanticsLabel('SIM'), findsOneWidget);
  });
}
