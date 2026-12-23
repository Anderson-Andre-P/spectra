import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/compass_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('turns the needle against the heading', (t, dark) async {
    await pumpApp(
      t,
      const CompassVisual(
        heading: 90,
        north: 'N',
        east: 'L',
        south: 'S',
        west: 'O',
        semanticsLabel: 'Compass',
      ),
      dark: dark,
    );
    expect(find.bySemanticsLabel('Compass'), findsOneWidget);
    final painter =
        t
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(CompassVisual),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as CompassPainter;
    expect(painter.needleAngle, closeTo(-1.5708, 1e-3));
    expect(painter.letters, ['N', 'L', 'S', 'O']);
  });
}
