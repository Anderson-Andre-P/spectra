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
    final fill = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byKey(AppBarMeter.barKey).first,
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(fill.color, colors.accent(AppAccent.violet));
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
