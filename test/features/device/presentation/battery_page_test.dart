import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/entities/battery_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/battery_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('words the charging state and the health', () {
    expect(
      BatteryPage.statusLabel(const DeviceStringsPt(), 'charging'),
      const DeviceStringsPt().charging,
    );
    expect(
      BatteryPage.statusLabel(const DeviceStringsPt(), 'not_charging'),
      const DeviceStringsPt().notCharging,
    );
    expect(
      BatteryPage.statusLabel(const DeviceStringsPt(), 'x'),
      const DeviceStringsPt().unknown,
    );
    expect(
      BatteryPage.healthLabel(const DeviceStringsPt(), 'good'),
      const DeviceStringsPt().healthGood,
    );
    expect(
      BatteryPage.healthLabel(const DeviceStringsPt(), null),
      const DeviceStringsPt().unknown,
    );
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
    expect(find.text(const DeviceStringsPt().discharging), findsOneWidget);
    expect(find.text('31,4 °C', findRichText: true), findsOneWidget);
    expect(find.text('Boa · 94%'), findsOneWidget);
    expect(find.text('4,12 V'), findsOneWidget);
    expect(find.text('-1.240 mA'), findsOneWidget);
    expect(find.text('5,1 W'), findsOneWidget);
    expect(find.text('4.747 mAh'), findsOneWidget);
    expect(find.text('212'), findsOneWidget);
  });
}
