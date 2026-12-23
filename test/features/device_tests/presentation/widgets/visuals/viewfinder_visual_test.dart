import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/viewfinder_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('paints the rear and the front variants', (t, dark) async {
    for (final face in [false, true]) {
      await pumpApp(
        t,
        ViewfinderVisual(zoomLabel: '1x', face: face, semanticsLabel: 'Finder'),
        dark: dark,
      );
      expect(find.bySemanticsLabel('Finder'), findsOneWidget);
      final painter =
          t
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(ViewfinderVisual),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as ViewfinderPainter;
      expect(painter.face, face);
      expect(painter.zoomLabel, '1x');
    }
  });

  testWidgets('the frame gradient follows the theme', (t) async {
    ViewfinderPainter painterFor(bool dark) =>
        t
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(ViewfinderVisual),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as ViewfinderPainter;
    const v = ViewfinderVisual(zoomLabel: '1x', semanticsLabel: 'F');
    await pumpApp(t, v);
    final light = painterFor(false).gradient;
    await pumpApp(t, v, dark: true);
    await t.pumpAndSettle();
    expect(painterFor(true).gradient, isNot(light));
  });
}
