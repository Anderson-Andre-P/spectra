import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/home/presentation/home_strings_pt.dart';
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
      const HomeStringsPt().tabHome,
      const HomeStringsPt().tabHardware,
      const HomeStringsPt().tabSensors,
      const HomeStringsPt().tabSystem,
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text(const HomeStringsPt().tabSensors));
    expect(tapped, 2);
  });
}
