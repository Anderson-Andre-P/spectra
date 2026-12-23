import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_gradient_scale.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('the bar runs mint, amber, coral by default', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(width: 200, child: AppGradientScale(position: .5)),
      dark: dark,
    );
    final bar = tester.widget<DecoratedBox>(
      find.byKey(AppGradientScale.barKey),
    );
    final gradient =
        (bar.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors, [
      AppScaleInk.cool,
      AppScaleInk.warm,
      AppScaleInk.hot,
    ]);
    expect(gradient.stops, AppGradientScale.defaultStops);
  });

  testBothThemes('given accents, the bar runs through them', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 200,
        child: AppGradientScale(
          position: .5,
          accents: [AppAccent.green, AppAccent.amber, AppAccent.red],
        ),
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    final bar = tester.widget<DecoratedBox>(
      find.byKey(AppGradientScale.barKey),
    );
    final gradient =
        (bar.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors, [
      colors.accent(AppAccent.green),
      colors.accent(AppAccent.amber),
      colors.accent(AppAccent.red),
    ]);
  });

  testWidgets('the marker sits at the position, clamped to the ends', (
    tester,
  ) async {
    Future<double?> markerLeft(double? position) async {
      await pumpApp(
        tester,
        SizedBox(width: 200, child: AppGradientScale(position: position)),
      );
      final scale = tester.getTopLeft(find.byType(AppGradientScale)).dx;
      final marker = find.byKey(AppGradientScale.markerKey);
      return marker.evaluate().isEmpty
          ? null
          : tester.getTopLeft(marker).dx - scale;
    }

    expect(await markerLeft(0), 0);
    final right = await markerLeft(2);
    final width = tester.getSize(find.byKey(AppGradientScale.markerKey)).width;
    expect(right, closeTo(200 - width, .01));
    expect(await markerLeft(.5), closeTo((200 - width) / 2, .01));
    expect(await markerLeft(null), isNull);
  });
}
