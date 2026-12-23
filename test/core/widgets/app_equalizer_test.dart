import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_equalizer.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('one bar per level, clamped, in the accent', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 200,
        child: AppEqualizer(levels: [.2, .9, -1, 3], accent: AppAccent.sky),
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    final bars = tester
        .widgetList<FractionallySizedBox>(find.byKey(AppEqualizer.barKey))
        .toList();
    expect([for (final b in bars) b.heightFactor], [.2, .9, 0, 1]);
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byKey(AppEqualizer.barKey).first,
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (box.decoration as BoxDecoration).color,
      colors.accent(AppAccent.sky),
    );
  });

  testBothThemes('a narrow place keeps only the newest bars', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 40,
        child: AppEqualizer(
          levels: [.1, .2, .3, .4, .5, .6, .7, .8, .9, 1],
          accent: AppAccent.sky,
        ),
      ),
      dark: dark,
    );
    final bars = tester
        .widgetList<FractionallySizedBox>(find.byKey(AppEqualizer.barKey))
        .toList();
    expect(bars, isNotEmpty);
    expect(bars.length, lessThan(10));
    expect(bars.last.heightFactor, 1);
    expect(tester.takeException(), isNull);
  });
}
