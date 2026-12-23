import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/wifi_signal_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('lights the first bars and shows the reading', (
    t,
    dark,
  ) async {
    await pumpApp(
      t,
      const WifiSignalVisual(
        level: 3,
        reading: '-52 dBm',
        semanticsLabel: 'Wi-Fi',
      ),
      dark: dark,
    );
    await t.pumpAndSettle();
    expect(find.text('-52 dBm'), findsOneWidget);
    final colors = t
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((w) => (w.decoration! as BoxDecoration).color)
        .toList();
    expect(colors, hasLength(4));
    expect(colors.take(3).toSet(), hasLength(1));
    expect(colors[3], isNot(colors[0]));
    expect(find.bySemanticsLabel('Wi-Fi'), findsOneWidget);
  });
}
