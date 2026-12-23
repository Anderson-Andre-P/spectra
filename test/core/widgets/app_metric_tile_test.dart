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

  testBothThemes('list style: the unit has the number\'s style, a % hugs it', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 169,
        child: Column(
          children: [
            AppMetricTile(
              style: AppMetricTileStyle.list,
              label: 'Memory',
              value: '5.2',
              unit: 'GB',
            ),
            AppMetricTile(
              style: AppMetricTileStyle.list,
              label: 'Battery',
              value: '82',
              unit: '%',
            ),
          ],
        ),
      ),
      dark: dark,
    );
    final value = tester.widget<Text>(find.text('5.2')).style!;
    final unit = tester.widget<Text>(find.text('GB')).style!;
    expect(unit.fontSize, value.fontSize);
    expect(unit.color, value.color);
    // "82%" has no gap, "5.2 GB" has one.
    final gap =
        tester.getTopLeft(find.text('GB')).dx -
        tester.getTopRight(find.text('5.2')).dx;
    final hug =
        tester.getTopLeft(find.text('%')).dx -
        tester.getTopRight(find.text('82')).dx;
    expect(gap, greaterThan(0));
    expect(hug, 0);
  });

  testBothThemes('wide style: the headline under the label, the number at '
      'the end', (tester, dark) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 340,
        child: AppMetricTile(
          style: AppMetricTileStyle.wide,
          label: 'CPU',
          value: '38',
          unit: '%',
          headline: 'Tensor G3 · 9 cores',
          visual: SizedBox(key: ValueKey('visual'), height: 8),
          caption: 'never shown',
        ),
      ),
      dark: dark,
    );
    expect(find.text('Tensor G3 · 9 cores'), findsOneWidget);
    final label = tester.getTopLeft(find.text('CPU'));
    expect(
      tester.getTopLeft(find.text('Tensor G3 · 9 cores')).dy,
      greaterThan(label.dy),
    );
    expect(
      tester.getTopLeft(find.text('38')).dx,
      greaterThan(tester.getTopLeft(find.text('Tensor G3 · 9 cores')).dx),
    );
    expect(find.byKey(const ValueKey('visual')), findsOneWidget);
  });

  testBothThemes('dashboard style: no dot, a large number', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 169,
        child: AppMetricTile(
          style: AppMetricTileStyle.dashboard,
          label: 'Temperature',
          value: '36',
          unit: '°C',
        ),
      ),
      dark: dark,
    );
    expect(find.byKey(AppMetricTile.dotKey), findsNothing);
    final value = tester.widget<Text>(find.text('36')).style!;
    final unit = tester.widget<Text>(find.text('°C')).style!;
    expect(value.fontSize, greaterThan(unit.fontSize!));
  });
}
