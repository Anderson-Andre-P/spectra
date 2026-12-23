import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_signal_bars.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('draws four bars and lights the first ones', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, const AppSignalBars(level: 3), dark: dark);
    expect(find.byType(DecoratedBox), findsAtLeastNWidgets(4));
    expect(find.byKey(AppSignalBars.litKey), findsOneWidget);
    final bars = tester.widgetList<SizedBox>(
      find.descendant(
        of: find.byType(AppSignalBars),
        matching: find.byType(SizedBox),
      ),
    );
    expect(bars.where((b) => b.height != null).length, 4);
  });

  testBothThemes('an out-of-range level is clamped, zero lights none', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, const AppSignalBars(level: 9), dark: dark);
    expect(find.byKey(AppSignalBars.litKey), findsOneWidget);
    await pumpApp(tester, const AppSignalBars(level: 0), dark: dark);
    expect(find.byKey(AppSignalBars.litKey), findsNothing);
  });
}
