import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_stat_card.dart';
import 'package:spectra/features/device/domain/entities/gpu_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/pages/gpu_page.dart';

import '../../../helpers/blue_chart.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

void main() {
  testBothThemes('GPU shows load, clock, the stack and the chart', (
    tester,
    dark,
  ) async {
    await pumpSection<GpuInfo>(
      tester,
      const GpuInfo(
        renderer: 'Mali-G715',
        vendor: 'ARM',
        glEsVersion: '3.2',
        glExtensionCount: 212,
        usagePercent: 24,
        frequencyMhz: 848,
        maxFrequencyMhz: 890,
      ),
      GpuPage(onBack: () {}),
      dark: dark,
      sample: (g) => g.usagePercent,
    );
    expect(find.text('24 %', findRichText: true), findsOneWidget);
    expect(find.text('848 MHz', findRichText: true), findsOneWidget);
    expect(find.text('máx. 890 MHz'), findsOneWidget);
    expect(find.text('212'), findsOneWidget);
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.title, 'Uso da GPU');
    expect(chart.size, AppChartSize.full);
    expect(chart.caption, 'mín. 24 % · máx. 24 % · últimos 60 s');
    expect(chart.endLabel, 'agora');
    expectBlueChart(tester, find.byType(AppChartCard), dark: dark);
  });

  testBothThemes('GPU without readings shows dashes and no chart', (
    tester,
    dark,
  ) async {
    await pumpSection<GpuInfo>(
      tester,
      const GpuInfo(renderer: 'Adreno'),
      GpuPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text(DeviceStrings.unavailable), findsWidgets);
    expect(find.byType(AppChartCard), findsNothing);
    expect(find.byType(AppStatCard), findsNWidgets(2));
  });
}
