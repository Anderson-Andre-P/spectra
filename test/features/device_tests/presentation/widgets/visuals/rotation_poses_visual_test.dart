import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device_tests/presentation/widgets/visuals/rotation_poses_visual.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testBothThemes('highlights only the current pose', (t, dark) async {
    await pumpApp(
      t,
      const RotationPosesVisual(
        current: RotationPose.landscape,
        semanticsLabel: 'Poses',
      ),
      dark: dark,
    );
    await t.pumpAndSettle();
    final colors = t
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((w) => (w.decoration! as BoxDecoration).color)
        .toList();
    expect(colors, hasLength(3));
    expect(colors[0], colors[2]);
    expect(colors[1], isNot(colors[0]));
    expect(find.bySemanticsLabel('Poses'), findsOneWidget);
  });
}
