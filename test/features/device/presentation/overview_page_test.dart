import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_stat_card.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/domain/entities/battery_info.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/device_info.dart';
import 'package:spectra/features/device/domain/entities/device_overview.dart';
import 'package:spectra/features/device/domain/entities/gpu_info.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/domain/entities/storage_info.dart';
import 'package:spectra/features/device/domain/entities/system_info.dart';
import 'package:spectra/features/device/domain/entities/thermal_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/pages/overview_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

const _overview = DeviceOverview(
  device: DeviceInfo(
    model: 'Pixel 8 Pro',
    manufacturer: 'google',
    codename: 'husky',
  ),
  system: SystemInfo(androidVersion: '15', apiLevel: 35, uptimeMs: 302400000),
  cpu: CpuInfo(chipset: 'Tensor G3', coreCount: 9, usagePercent: 38),
  gpu: GpuInfo(renderer: 'Mali-G715', usagePercent: 24),
  memory: MemoryInfo(totalBytes: 11200000000, availableBytes: 6000000000),
  storage: StorageInfo(totalBytes: 240000000000, freeBytes: 98000000000),
  battery: BatteryInfo(levelPercent: 82, status: 'discharging'),
  thermal: ThermalInfo(zones: [ThermalZone(name: 'cpu', temperatureC: 36)]),
);

void main() {
  test('writes the subtitle, the hero line and the chips', () {
    expect(
      OverviewPage.subtitle(const DeviceStringsPt(), _overview),
      'Pixel 8 Pro · Android 15 · ligado há 3 d 12 h',
    );
    expect(
      OverviewPage.heroDetails(const DeviceStringsPt(), _overview),
      'Google · husky · Tensor G3 · 9 núcleos',
    );
    expect(OverviewPage.heroChips(const DeviceStringsPt(), _overview), [
      'Android 15',
      'API 35',
      '12 GB de RAM',
    ]);
  });

  test('copes with a phone that reports nothing', () {
    const empty = DeviceOverview();
    expect(OverviewPage.heroDetails(const DeviceStringsPt(), empty), isEmpty);
    expect(OverviewPage.heroChips(const DeviceStringsPt(), empty), isEmpty);
    expect(
      OverviewPage.subtitle(const DeviceStringsPt(), empty),
      contains(DeviceStrings.unavailable),
    );
  });

  testBothThemes('home shows the phone and its six vital signs', (
    tester,
    dark,
  ) async {
    await pumpSection<DeviceOverview>(
      tester,
      _overview,
      OverviewPage(onOpenSettings: () {}),
      dark: dark,
    );
    expect(find.text('Pixel 8 Pro'), findsWidgets);
    expect(find.text('38 %', findRichText: true), findsOneWidget);
    expect(find.text('5,2 GB', findRichText: true), findsOneWidget);
    expect(find.text('82 %', findRichText: true), findsOneWidget);
    expect(find.text('36 °C', findRichText: true), findsOneWidget);
    expect(find.text('142 GB', findRichText: true), findsOneWidget);
    expect(find.text('24 %', findRichText: true), findsOneWidget);
  });

  testBothThemes('each home card shows the icon of its reading', (
    tester,
    dark,
  ) async {
    await pumpSection<DeviceOverview>(
      tester,
      _overview,
      OverviewPage(onOpenSettings: () {}),
      dark: dark,
    );
    const s = DeviceStringsPt();
    final icons = {
      s.cpu: Icons.memory,
      s.gpu: Icons.developer_board,
      s.ramLabel: Icons.sd_card,
      s.battery: Icons.battery_std,
      s.temperature: Icons.thermostat,
      s.storage: Icons.storage,
    };
    for (final MapEntry(key: label, value: icon) in icons.entries) {
      final card = find.byWidgetPredicate(
        (w) => w is AppStatCard && w.label == label,
      );
      await tester.scrollUntilVisible(card, 100);
      expect(
        find.descendant(of: card, matching: find.byIcon(icon)),
        findsOneWidget,
        reason: label,
      );
    }
    expect(find.byIcon(Icons.show_chart), findsNothing);
  });

  testBothThemes('home shows dashes for what is missing', (tester, dark) async {
    await pumpSection<DeviceOverview>(
      tester,
      const DeviceOverview(device: DeviceInfo(model: 'X')),
      OverviewPage(onOpenSettings: () {}),
      dark: dark,
    );
    expect(find.text(DeviceStrings.unavailable), findsWidgets);
  });

  testWidgets('the gear opens the settings', (tester) async {
    var opened = 0;
    await pumpSection<DeviceOverview>(
      tester,
      _overview,
      OverviewPage(onOpenSettings: () => opened++),
    );
    await tester.tap(find.byTooltip(const DeviceStringsPt().settings));
    expect(opened, 1);
  });
}
