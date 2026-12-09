import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_stat_card.dart';
import 'package:spectra/features/device/domain/entities/thermal_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/thermal_page.dart';

import '../../../helpers/blue_chart.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  test('tones a temperature by how hot it is', () {
    expect(ThermalPage.toneFor(null), AppTone.neutral);
    expect(ThermalPage.toneFor(31), AppTone.success);
    expect(ThermalPage.toneFor(41), AppTone.alert);
    expect(ThermalPage.toneFor(50), AppTone.danger);
  });

  testBothThemes('thermal shows four readings, the chart and the state', (
    tester,
    dark,
  ) async {
    await pumpSection<ThermalInfo>(
      tester,
      const ThermalInfo(
        status: 'none',
        isThrottling: false,
        batteryTemperatureC: 31.4,
        zoneCount: 27,
        zones: [
          ThermalZone(name: 'cpu-big', temperatureC: 41),
          ThermalZone(name: 'gpu', temperatureC: 38),
          ThermalZone(name: 'skin', temperatureC: 34),
        ],
      ),
      ThermalPage(onBack: () {}),
      dark: dark,
      sample: (t) => t.cpuTemperatureC,
    );
    expect(find.byType(AppStatCard), findsNWidgets(4));
    expect(find.text('41 °C', findRichText: true), findsWidgets);
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.title, 'Temperatura da CPU');
    expect(chart.size, AppChartSize.full);
    // 41 °C used to turn the chart orange; it stays blue.
    expectBlueChart(tester, find.byType(AppChartCard), dark: dark);
    expect(chart.value, '41');
    expect(chart.unit, '°C');
    expect(chart.caption, 'mín. 41 °C · máx. 41 °C · últimos 10 min');
    expect(chart.startLabel, '−10 min');
    expect(chart.endLabel, 'agora');
    expect(find.text(const DeviceStringsPt().thermalNone), findsOneWidget);
    expect(find.text(const DeviceStringsPt().inactive), findsOneWidget);
    expect(find.text('27'), findsOneWidget);
  });
}
