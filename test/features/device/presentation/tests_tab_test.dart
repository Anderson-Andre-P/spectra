import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/capability_tests.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/tests_tab.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('words a capability check', () {
    expect(
      TestsTab.check(const DeviceStringsPt(), true),
      const DeviceStringsPt().passed,
    );
    expect(
      TestsTab.check(const DeviceStringsPt(), false),
      const DeviceStringsPt().missing,
    );
    expect(
      TestsTab.check(const DeviceStringsPt(), null),
      const DeviceStringsPt().notTested,
    );
  });

  testBothThemes('shows what is present, missing and untested', (
    tester,
    dark,
  ) async {
    await pumpSection<CapabilityTests>(
      tester,
      const CapabilityTests(
        display: true,
        multitouchPoints: 10,
        flashlight: true,
        vibration: false,
      ),
      const Scaffold(body: TestsTab()),
      dark: dark,
    );
    expect(
      find.text('10 pontos · ${const DeviceStringsPt().passed}'),
      findsOneWidget,
    );
    expect(find.text(const DeviceStringsPt().missing), findsOneWidget);
    expect(find.text(const DeviceStringsPt().notTested), findsWidgets);
  });

  testBothThemes('no touch points counts as missing', (tester, dark) async {
    await pumpSection<CapabilityTests>(
      tester,
      const CapabilityTests(multitouchPoints: 0),
      const Scaffold(body: TestsTab()),
      dark: dark,
    );
    expect(find.text(const DeviceStringsPt().missing), findsOneWidget);
  });
}
