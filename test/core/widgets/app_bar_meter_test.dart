import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_bar_meter.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('one bar per value, filled to it, with labels', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 300,
        child: AppBarMeter(
          values: [.25, 1, null, 2],
          labels: ['0', '1', '2', '3'],
          accent: AppAccent.violet,
        ),
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    final bars = tester
        .widgetList<FractionallySizedBox>(find.byKey(AppBarMeter.barKey))
        .toList();
    expect([for (final b in bars) b.heightFactor], [.25, 1, 0, 1]);
    expect(find.text('3'), findsOneWidget);
    final fill = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byKey(AppBarMeter.barKey).first,
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (fill.decoration as BoxDecoration).color,
      colors.accent(AppAccent.violet),
    );
  });

  testBothThemes('each bar can take its own accent, a minimum fill and a '
      'fade', (tester, dark) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 300,
        child: AppBarMeter(
          values: [.01, 0, null],
          accents: [AppAccent.violet, AppAccent.blue, AppAccent.green],
          height: 100,
          minFill: 10,
          gradient: true,
        ),
      ),
      dark: dark,
    );
    final colors = dark ? AppColors.dark : AppColors.light;
    final bars = tester
        .widgetList<FractionallySizedBox>(find.byKey(AppBarMeter.barKey))
        .toList();
    // A reading never draws less than the minimum; no reading draws none.
    expect([for (final b in bars) b.heightFactor], [.1, .1, 0]);
    final fills = [
      for (final bar in find.byKey(AppBarMeter.barKey).evaluate())
        (tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byWidget(bar.widget),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .gradient!
            .colors
            .first,
    ];
    expect(fills, [
      colors.accent(AppAccent.violet),
      colors.accent(AppAccent.blue),
      colors.accent(AppAccent.green),
    ]);
  });

  testWidgets('the load above, the index and the clock below each bar', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 300,
        child: AppBarMeter(
          values: [.5, .25],
          topLabels: ['50', '25'],
          labels: ['C0', 'C1'],
          subLabels: ['2.91', '1.70'],
          barWidth: 20,
        ),
      ),
    );
    for (final t in ['50', '25', 'C0', 'C1', '2.91', '1.70']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    // The bar is the width asked for, whatever the column around it.
    expect(
      tester
          .getSize(
            find
                .ancestor(
                  of: find.byKey(AppBarMeter.barKey).first,
                  matching: find.byType(SizedBox),
                )
                .first,
          )
          .width,
      20,
    );
  });

  testWidgets('semanticLabel replaces the labels', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const SizedBox(
        width: 100,
        child: AppBarMeter(
          values: [.5],
          labels: ['0'],
          semanticLabel: 'Core load',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Core load'), findsOneWidget);
    handle.dispose();
  });
}
