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
    final handle = tester.ensureSemantics();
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
    // The selected tab shows its label; the others are icon-only and keep
    // theirs for screen readers.
    expect(find.text(const HomeStringsPt().tabDashboard), findsOneWidget);
    for (final label in [
      const HomeStringsPt().tabHardware,
      const HomeStringsPt().tabSensors,
      const HomeStringsPt().tabSystem,
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    expect(find.byIcon(Icons.space_dashboard), findsOneWidget);
    expect(find.byIcon(Icons.tune), findsOneWidget);
    expect(find.byIcon(Icons.insights), findsOneWidget);
    expect(find.byIcon(Icons.info), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights));
    expect(tapped, 2);
    handle.dispose();
  });
}
