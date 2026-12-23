import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/widgets/app_delta_bars.dart';
import 'package:spectra/core/widgets/app_ring_gauge.dart';
import 'package:spectra/features/device/domain/entities/battery_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/battery_page.dart';
import 'package:spectra/features/device/presentation/widgets/battery_glyph.dart';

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

  test('derives the time left only from real readings', () {
    expect(
      BatteryPage.timeLeft(
        const BatteryInfo(
          status: 'discharging',
          chargeCounterUah: 3000000,
          currentUa: -500000,
        ),
      ),
      const Duration(hours: 6),
    );
    expect(
      BatteryPage.timeLeft(
        const BatteryInfo(
          status: 'charging',
          chargeCounterUah: 1000000,
          chargeFullUah: 3000000,
          currentUa: 1000000,
        ),
      ),
      const Duration(hours: 2),
    );
    expect(
      BatteryPage.timeLeft(const BatteryInfo(status: 'discharging')),
      isNull,
    );
    expect(
      BatteryPage.timeLeft(
        const BatteryInfo(
          status: 'full',
          chargeCounterUah: 3000000,
          currentUa: 100000,
        ),
      ),
      isNull,
    );
    expect(
      BatteryPage.timeLeft(
        const BatteryInfo(
          status: 'discharging',
          chargeCounterUah: 3000000,
          currentUa: -1000,
        ),
      ),
      isNull,
    );
  });

  test('words the charger', () {
    const s = DeviceStringsPt();
    expect(BatteryPage.pluggedLabel(s, 'usb'), s.pluggedUsb);
    expect(BatteryPage.pluggedLabel(s, 'none'), s.notPlugged);
    expect(BatteryPage.pluggedLabel(s, null), '—');
  });

  const full = BatteryInfo(
    levelPercent: 82,
    status: 'discharging',
    plugged: 'none',
    health: 'good',
    temperatureC: 31.4,
    voltageMv: 4120,
    currentUa: -1240000,
    chargeCounterUah: 3500000,
    chargeFullUah: 4747000,
    designCapacityMah: 5050,
    technology: 'Li-ion',
    cycleCount: 212,
  );

  testBothThemes('battery shows level, health and electrical figures', (
    tester,
    dark,
  ) async {
    await pumpSection<BatteryInfo>(
      tester,
      full,
      BatteryPage(onBack: () {}),
      dark: dark,
    );
    const s = DeviceStringsPt();
    expect(find.byType(BatteryGlyph), findsOneWidget);
    expect(find.text('82'), findsOneWidget);
    expect(find.textContaining(s.discharging), findsOneWidget);
    expect(find.textContaining('2 h 49 min'), findsOneWidget);
    expect(find.text('31,4 °C'), findsOneWidget);
    expect(find.text('Boa'), findsOneWidget);
    expect(find.text('4,12 V'), findsOneWidget);
    expect(find.text('5,1 W'), findsOneWidget);
    expect(find.text('4.747 mAh'), findsOneWidget);
    expect(find.text('5.050 mAh'), findsOneWidget);
    expect(find.text('212'), findsOneWidget);
    expect(find.text('Li-ion'), findsOneWidget);
    expect(find.text(s.notPlugged), findsOneWidget);
    expect(find.byType(AppRingGauge), findsOneWidget);
    // No current history yet: no current chart.
    expect(find.byType(AppDeltaBars), findsNothing);
  });

  testBothThemes('battery plots the current it drew', (tester, dark) async {
    await pumpSection<BatteryInfo>(
      tester,
      full,
      BatteryPage(onBack: () {}),
      dark: dark,
      lanes: [(b) => (b.currentUa ?? 0) / 1000],
      interval: const Duration(seconds: 1),
    );
    expect(find.byType(AppDeltaBars), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(AppDeltaBars), findsOneWidget);
    expect(find.byKey(AppDeltaBars.negativeKey), findsNWidgets(2));
    expect(find.text('-1.240 mA'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testBothThemes('battery shows dashes and no ring without readings', (
    tester,
    dark,
  ) async {
    await pumpSection<BatteryInfo>(
      tester,
      const BatteryInfo(),
      BatteryPage(onBack: () {}),
      dark: dark,
    );
    expect(find.byType(AppRingGauge), findsNothing);
    expect(find.text('—'), findsWidgets);
  });

  test('while charging the platform estimate to full wins', () {
    expect(
      BatteryPage.timeLeft(
        const BatteryInfo(status: 'charging', chargeTimeRemainingMs: 5400000),
      ),
      const Duration(minutes: 90),
    );
    expect(
      BatteryPage.timeLeft(
        const BatteryInfo(status: 'charging', chargeTimeRemainingMs: 999999999),
      ),
      isNull,
    );
  });
}
