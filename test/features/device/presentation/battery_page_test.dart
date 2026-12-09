import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/entities/battery_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/pages/battery_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('words the charging state and the health', () {
    expect(BatteryPage.statusLabel('charging'), DeviceStrings.charging);
    expect(BatteryPage.statusLabel('not_charging'), DeviceStrings.notCharging);
    expect(BatteryPage.statusLabel('x'), DeviceStrings.unknown);
    expect(BatteryPage.healthLabel('good'), DeviceStrings.healthGood);
    expect(BatteryPage.healthLabel(null), DeviceStrings.unknown);
  });

  testBothThemes('battery shows level, temperature and electrical rows', (
    tester,
    dark,
  ) async {
    await pumpSection<BatteryInfo>(
      tester,
      const BatteryInfo(
        levelPercent: 82,
        status: 'discharging',
        health: 'good',
        temperatureC: 31.4,
        voltageMv: 4120,
        currentUa: -1240000,
        chargeFullUah: 4747000,
        designCapacityMah: 5050,
        technology: 'Li-ion',
        cycleCount: 212,
      ),
      BatteryPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text('82 %', findRichText: true), findsOneWidget);
    expect(find.text(DeviceStrings.discharging), findsOneWidget);
    expect(find.text('31,4 °C', findRichText: true), findsOneWidget);
    expect(find.text('Boa · 94%'), findsOneWidget);
    expect(find.text('4,12 V'), findsOneWidget);
    expect(find.text('-1.240 mA'), findsOneWidget);
    expect(find.text('5,1 W'), findsOneWidget);
    expect(find.text('4.747 mAh'), findsOneWidget);
    expect(find.text('212'), findsOneWidget);
  });
}
