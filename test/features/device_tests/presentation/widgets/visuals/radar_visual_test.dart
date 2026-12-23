import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/radar_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('paints a radar with a semantics label', (t, dark) async {
    await pumpApp(
      t,
      const RadarVisual(
        dots: [
          RadarDot(angle: 90, radius: .5),
          RadarDot(angle: 10, radius: 1, used: false),
        ],
        semanticsLabel: 'Satellites',
      ),
      dark: dark,
    );
    expect(find.bySemanticsLabel('Satellites'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  test('repaints only when the dots or the colour change', () {
    const dots = [RadarDot(angle: 0, radius: .5)];
    const a = RadarPainter(color: Color(0xFF00FF00), dots: dots);
    expect(
      a.shouldRepaint(const RadarPainter(color: Color(0xFF00FF00), dots: dots)),
      isFalse,
    );
    expect(
      a.shouldRepaint(const RadarPainter(color: Color(0xFF00FF00), dots: [])),
      isTrue,
    );
  });
}
