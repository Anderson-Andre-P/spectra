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

  testBothThemes('a thick bar is taller and may fade its fill', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          SizedBox(width: 200, child: AppRangeBar(value: .5)),
          SizedBox(
            width: 200,
            child: AppRangeBar(value: .5, thick: true, gradient: true),
          ),
        ],
      ),
      dark: dark,
    );
    final bars = tester.widgetList(find.byType(AppRangeBar)).toList();
    final thin = tester.getSize(find.byWidget(bars.first as Widget)).height;
    final thick = tester.getSize(find.byWidget(bars.last as Widget)).height;
    expect(thick, greaterThan(thin));
    final fills = find.byKey(AppRangeBar.fillKey);
    BoxDecoration look(int i) =>
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: fills.at(i),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(look(0).gradient, isNull);
    expect(look(0).color, isNotNull);
    expect(look(1).gradient, isNotNull);
    // Both ends of the fill are round.
    expect(look(1).borderRadius, isNotNull);
  });
}
