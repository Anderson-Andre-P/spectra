import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_segment_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('shares are proportions of the sum, then the rest of the total', () {
    const segments = [
      AppSegment(value: 1, accent: AppAccent.blue),
      AppSegment(value: 3, accent: AppAccent.green),
      AppSegment(value: 0, accent: AppAccent.red),
    ];
    expect(AppSegmentBar.shares(segments, null), [.25, .75, 0]);
    expect(AppSegmentBar.shares(segments, 8), [.125, .375, .5]);
    expect(AppSegmentBar.shares(const [], null), [0]);
  });

  testBothThemes('draws one coloured slice per positive segment', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 300,
        child: AppSegmentBar(
          total: 100,
          segments: [
            AppSegment(value: 50, accent: AppAccent.violet),
            AppSegment(value: 25, accent: AppAccent.sky),
            AppSegment(value: 0, accent: AppAccent.red),
          ],
        ),
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    final fills = tester
        .widgetList<ColoredBox>(
          find.descendant(
            of: find.byType(AppSegmentBar),
            matching: find.byType(ColoredBox),
          ),
        )
        .map((b) => b.color)
        .toList();
    expect(fills, contains(colors.accent(AppAccent.violet)));
    expect(fills, contains(colors.accent(AppAccent.sky)));
    expect(fills, isNot(contains(colors.accent(AppAccent.red))));
    // The 50 slice is about twice the 25 one.
    final boxes = find.descendant(
      of: find.byType(AppSegmentBar),
      matching: find.byType(Expanded),
    );
    final w = [
      for (final e in boxes.evaluate())
        tester.getSize(find.byWidget(e.widget)).width,
    ];
    expect(w[0] / w[1], closeTo(2, .1));
  });
}
