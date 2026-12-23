import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_range_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('the fill follows the value, clamped', (tester, dark) async {
    Future<double> fill(double? v) async {
      await pumpApp(
        tester,
        SizedBox(width: 200, child: AppRangeBar(value: v)),
        dark: dark,
      );
      return tester
          .widget<FractionallySizedBox>(find.byKey(AppRangeBar.fillKey))
          .widthFactor!;
    }

    expect(await fill(.4), .4);
    expect(await fill(2), 1);
    expect(await fill(null), 0);
  });

  testBothThemes('the marker sits at the end of the fill', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(width: 200, child: AppRangeBar(value: 1, marker: true)),
      dark: dark,
    );
    final bar = tester.getRect(find.byType(AppRangeBar));
    final marker = tester.getRect(find.byKey(AppRangeBar.markerKey));
    expect(marker.right, closeTo(bar.right, .01));
  });

  testBothThemes('no value draws no marker', (tester, dark) async {
    await pumpApp(
      tester,
      const SizedBox(width: 200, child: AppRangeBar(value: null, marker: true)),
      dark: dark,
    );
    expect(find.byKey(AppRangeBar.markerKey), findsNothing);
  });
}
