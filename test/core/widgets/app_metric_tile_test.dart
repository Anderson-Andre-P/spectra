import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_metric_tile.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows label, value, unit, visual and caption', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 169,
        child: AppMetricTile(
          label: 'Temperature',
          value: '38',
          unit: '°C',
          accent: AppAccent.orange,
          visual: SizedBox(key: ValueKey('visual'), height: 8),
          caption: 'GPU zone',
        ),
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    expect(find.text('TEMPERATURE'), findsOneWidget);
    expect(find.text('38'), findsOneWidget);
    expect(find.text('°C'), findsOneWidget);
    expect(find.byKey(const ValueKey('visual')), findsOneWidget);
    expect(find.text('GPU zone'), findsOneWidget);
    final dot = tester.widget<DecoratedBox>(find.byKey(AppMetricTile.dotKey));
    expect(
      (dot.decoration as BoxDecoration).color,
      colors.accent(AppAccent.orange),
    );
  });

  testWidgets('onTap makes it a button', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      SizedBox(
        width: 169,
        child: AppMetricTile(label: 'a', value: '1', onTap: () => taps++),
      ),
    );
    await tester.tap(find.byType(AppMetricTile));
    expect(taps, 1);
  });
}
