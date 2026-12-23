import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_plot_card.dart';
import 'package:spectra/core/widgets/app_tone.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_gradient_scale.dart';
import 'package:spectra/core/widgets/app_hero_card.dart';
import 'package:spectra/features/device/domain/entities/thermal_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/thermal_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('tones a temperature by how hot it is', () {
    expect(ThermalPage.toneFor(null), AppTone.neutral);
    expect(ThermalPage.toneFor(31), AppTone.success);
    expect(ThermalPage.toneFor(41), AppTone.alert);
    expect(ThermalPage.toneFor(50), AppTone.danger);
  });

  test('marks a temperature on the scale and picks its accent', () {
    expect(ThermalPage.scalePosition(20), 0);
    expect(ThermalPage.scalePosition(50), .5);
    expect(ThermalPage.scalePosition(95), 1);
    expect(ThermalPage.scalePosition(5), 0);
    expect(ThermalPage.accentFor(31), AppAccent.green);
    expect(ThermalPage.accentFor(41), AppAccent.amber);
    expect(ThermalPage.accentFor(50), AppAccent.red);
    expect(ThermalPage.accentFor(null), AppAccent.slate);
  });

  test('lists the known zones, then only the hottest of the others', () {
    const s = DeviceStringsPt();
    final rows = ThermalPage.zoneRows(
      s,
      const ThermalInfo(
        batteryTemperatureC: 31,
        zones: [
          ThermalZone(name: 'cpu-big', temperatureC: 41),
          ThermalZone(name: 'modem', temperatureC: 36),
          ThermalZone(name: 'pa', temperatureC: 39),
          ThermalZone(name: 'wlan', temperatureC: 33),
        ],
      ),
      extra: 2,
    );
    expect(rows, [
      (s.cpu, 41.0),
      (s.battery, 31.0),
      (s.zone('pa'), 39.0),
      (s.zone('modem'), 36.0),
    ]);
    expect(ThermalPage.zoneRows(s, const ThermalInfo()), isEmpty);
  });

  const info = ThermalInfo(
    status: 'none',
    isThrottling: false,
    batteryTemperatureC: 31.4,
    zoneCount: 27,
    zones: [
      ThermalZone(name: 'cpu-big', temperatureC: 41),
      ThermalZone(name: 'gpu', temperatureC: 38),
      ThermalZone(name: 'skin', temperatureC: 34),
    ],
  );

  testBothThemes('thermal shows the hero, the zones, the chart and the state', (
    tester,
    dark,
  ) async {
    const s = DeviceStringsPt();
    await pumpSection<ThermalInfo>(
      tester,
      info,
      ThermalPage(onBack: () {}),
      dark: dark,
      sample: (t) => t.cpuTemperatureC,
    );
    expect(find.byType(AppHeroCard), findsOneWidget);
    // One scale per zone: processor, graphics, battery and surface.
    expect(find.byType(AppGradientScale), findsNWidgets(4));
    expect(find.text('41 °C'), findsOneWidget);
    expect(find.text('31,4 °C'), findsOneWidget);
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.title, 'Temperatura da CPU · 10 min');
    expect(chart.series.single.accent, AppAccent.orange);
    expect(find.text('°C'), findsWidgets);
    expect(
      find.text('mín. 41 °C · máx. 41 °C · últimos 10 min'),
      findsOneWidget,
    );
    // The state shows in the hero and in its tile; no threshold is drawn.
    expect(find.text(s.thermalNone), findsOneWidget);
    expect(find.textContaining(s.noThrottling), findsOneWidget);
    expect(find.text(s.inactive), findsOneWidget);
    expect(find.text('27'), findsNWidgets(2));
  });

  testBothThemes('thermal says when the system is throttling', (
    tester,
    dark,
  ) async {
    const s = DeviceStringsPt();
    await pumpSection<ThermalInfo>(
      tester,
      const ThermalInfo(status: 'severe', isThrottling: true),
      ThermalPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text(s.active), findsOneWidget);
    expect(find.byType(AppGradientScale), findsNothing);
    expect(find.textContaining(s.thermalSevere), findsWidgets);
  });

  testBothThemes('thermal shows how close it is to the throttling limit', (
    tester,
    dark,
  ) async {
    await pumpSection<ThermalInfo>(
      tester,
      const ThermalInfo(status: 'none', headroom: .62),
      ThermalPage(onBack: () {}),
      dark: dark,
    );
    const s = DeviceStringsPt();
    expect(find.text(s.heatLoad.toUpperCase()), findsOneWidget);
    expect(find.text(s.heatLoadValue('62%')), findsOneWidget);
  });
}
