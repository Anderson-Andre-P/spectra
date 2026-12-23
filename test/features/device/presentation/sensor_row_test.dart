import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_sparkline.dart';
import 'package:spectra/features/device/presentation/widgets/sensor_row.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testBothThemes('a sensor row shows its reading and a sparkline', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SensorRow(
        name: 'Luz',
        detail: 'lx',
        reading: '320 lx',
        icon: Icons.light_mode,
        accent: AppAccent.amber,
        history: [300, 310, 320],
      ),
      dark: dark,
    );
    expect(find.text('Luz'), findsOneWidget);
    expect(find.text('320 lx'), findsOneWidget);
    expect(find.byType(AppSparkline), findsOneWidget);
  });

  testBothThemes('a sensor row draws no line under two readings', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SensorRow(
        name: 'Passos',
        reading: '4.812',
        icon: Icons.directions_walk,
        accent: AppAccent.slate,
        history: [4812],
      ),
      dark: dark,
    );
    expect(find.byType(AppSparkline), findsNothing);
  });
}
