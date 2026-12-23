import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/widgets/detail_chart_card.dart';

import '../../../helpers/blue_chart.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testBothThemes('without a reading it shows a dash and collects data', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      const DetailChartCard(
        title: 'Uso da GPU',
        icon: Icons.developer_board,
        current: null,
        unit: '%',
        history: [],
        window: DetailChartWindow.minute,
      ),
      dark: dark,
    );
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.value, DeviceStrings.unavailable);
    expect(chart.unit, isNull);
    expect(chart.caption, 'últimos 60 s');
    expect(chart.collectingLabel, 'Coletando dados…');
  });

  testBothThemes('min and max come from the history', (tester, dark) async {
    await pumpApp(
      tester,
      const DetailChartCard(
        title: 'Temperatura da CPU',
        icon: Icons.thermostat,
        current: 41,
        unit: '°C',
        history: [36, 38.4, 42, 41],
        window: DetailChartWindow.tenMinutes,
      ),
      dark: dark,
    );
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.caption, 'mín. 36 °C · máx. 42 °C · últimos 10 min');
    expect(chart.collectingLabel, isNull);
    // A warm reading no longer recolours the chart.
    expect(chart.series.single.shade, AppChartShade.primary);
    expectBlueChart(tester, find.byType(AppChartCard), dark: dark);
  });
}
