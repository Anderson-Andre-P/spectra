import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/device_overview.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/hardware_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  testBothThemes('lists every part and opens the one tapped', (
    tester,
    dark,
  ) async {
    HardwarePart? opened;
    await pumpSection<DeviceOverview>(
      tester,
      const DeviceOverview(cpu: CpuInfo(chipset: 'Tensor G3', coreCount: 9)),
      HardwarePage(onOpen: (p) => opened = p),
      dark: dark,
    );
    expect(find.text(const DeviceStringsPt().hardwareTitle), findsOneWidget);
    expect(find.text('Tensor G3 · 9 núcleos'), findsOneWidget);
    for (final part in HardwarePart.values) {
      await tester.scrollUntilVisible(find.byKey(ValueKey(part)), 100);
      expect(find.text(part.title(const DeviceStringsPt())), findsOneWidget);
    }

    await tester.tap(find.text(const DeviceStringsPt().thermal));
    expect(opened, HardwarePart.thermal);
  });

  testBothThemes('each part shows the icon of what it is', (
    tester,
    dark,
  ) async {
    await pumpSection<DeviceOverview>(
      tester,
      const DeviceOverview(),
      HardwarePage(onOpen: (_) {}),
      dark: dark,
    );
    const icons = {
      HardwarePart.cpu: Icons.memory,
      HardwarePart.gpu: Icons.developer_board,
      HardwarePart.memory: Icons.sd_card,
      HardwarePart.storage: Icons.storage,
      HardwarePart.battery: Icons.battery_std,
      HardwarePart.thermal: Icons.thermostat,
    };
    for (final MapEntry(key: part, value: icon) in icons.entries) {
      final row = find.byKey(ValueKey(part));
      await tester.scrollUntilVisible(row, 100);
      expect(
        find.descendant(of: row, matching: find.byIcon(icon)),
        findsOneWidget,
        reason: part.name,
      );
    }
  });
}
