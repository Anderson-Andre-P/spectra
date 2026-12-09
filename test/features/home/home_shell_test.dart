import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/home/presentation/home_strings.dart';
import 'package:spectra/features/home/presentation/pages/home_shell.dart';

import '../../helpers/pump_app.dart';

void main() {
  testBothThemes('shows the four tabs and reports the one tapped', (
    tester,
    dark,
  ) async {
    int? tapped;
    await pumpApp(
      tester,
      HomeShell(
        currentIndex: 0,
        onTabSelected: (i) => tapped = i,
        child: const SizedBox.shrink(),
      ),
      dark: dark,
    );
    for (final label in [
      HomeStrings.tabHome,
      HomeStrings.tabHardware,
      HomeStrings.tabSensors,
      HomeStrings.tabSystem,
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text(HomeStrings.tabSensors));
    expect(tapped, 2);
  });
}
