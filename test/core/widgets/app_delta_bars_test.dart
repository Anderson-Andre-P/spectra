import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_delta_bars.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('a reading above zero rises, one below hangs', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 200,
        child: AppDeltaBars(values: [500, -1000, null, 0]),
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    expect(find.byKey(AppDeltaBars.positiveKey), findsNWidgets(2));
    expect(find.byKey(AppDeltaBars.negativeKey), findsOneWidget);
    expect(find.byKey(AppDeltaBars.centerKey), findsOneWidget);
    final up = tester.widget<DecoratedBox>(
      find.byKey(AppDeltaBars.positiveKey).first,
    );
    final down = tester.widget<DecoratedBox>(
      find.byKey(AppDeltaBars.negativeKey),
    );
    expect(
      (up.decoration as BoxDecoration).color,
      colors.accent(AppAccent.green),
    );
    expect(
      (down.decoration as BoxDecoration).color,
      colors.accent(AppAccent.amber),
    );
  });

  testWidgets('the tallest reading fills its half, the others scale', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 200,
        child: AppDeltaBars(values: [-1000, -500], height: 100),
      ),
    );
    final heights = [
      for (final e in find.byKey(AppDeltaBars.negativeKey).evaluate())
        tester.getSize(find.byWidget(e.widget)).height,
    ];
    expect(heights[0], closeTo(50, .1));
    expect(heights[1], closeTo(25, .1));
  });

  testWidgets('semanticLabel is what a screen reader hears', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const SizedBox(
        width: 100,
        child: AppDeltaBars(values: [1], semanticLabel: 'Current'),
      ),
    );
    expect(find.bySemanticsLabel('Current'), findsOneWidget);
    handle.dispose();
  });
}
