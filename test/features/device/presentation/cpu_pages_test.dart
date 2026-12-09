import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/cpu_cores_page.dart';
import 'package:spectra/features/device/presentation/pages/cpu_page.dart';

import '../../../helpers/blue_chart.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

const _cpu = CpuInfo(
  chipset: 'Tensor G3',
  is64Bit: true,
  abis: ['arm64-v8a'],
  coreCount: 3,
  governor: 'schedutil',
  usagePercent: 38,
  cores: [
    CpuCore(
      index: 0,
      minKhz: 400000,
      maxKhz: 2910000,
      curKhz: 2910000,
      part: '0xd4e',
    ),
    CpuCore(index: 1, minKhz: 400000, maxKhz: 2370000, curKhz: 1185000),
    CpuCore(index: 2, minKhz: 400000, maxKhz: 2370000, curKhz: 2370000),
  ],
);

void main() {
  test('groups the cores by their top speed', () {
    expect(CpuPage.coreLayout(_cpu), '3 (1 + 2)');
    expect(CpuPage.coreLayout(const CpuInfo()), DeviceStrings.unavailable);
    expect(CpuPage.coreLayout(const CpuInfo(coreCount: 8)), '8');
  });

  testBothThemes('CPU shows the chipset, ranges and the chart', (
    tester,
    dark,
  ) async {
    var cores = 0;
    await pumpSection<CpuInfo>(
      tester,
      _cpu,
      CpuPage(onBack: () {}, onOpenCores: () => cores++),
      dark: dark,
      sample: (c) => c.usage,
    );
    expect(find.text('Tensor G3'), findsOneWidget);
    expect(find.text('3 (1 + 2)'), findsOneWidget);
    expect(find.text('400 MHz – 2,91 GHz'), findsOneWidget);
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.title, 'Uso da CPU');
    expect(chart.size, AppChartSize.full);
    expect(chart.series.single.shade, AppChartShade.primary);
    expectBlueChart(tester, find.byType(AppChartCard), dark: dark);
    expect(chart.value, '38');
    expect(chart.unit, '%');
    expect(chart.caption, 'mín. 38 % · máx. 38 % · últimos 60 s');
    expect(chart.startLabel, '−60 s');
    expect(chart.endLabel, 'agora');
    expect(chart.collectingLabel, 'Coletando dados…');

    await tester.tap(find.text(const DeviceStringsPt().perCoreFrequency));
    expect(cores, 1);
  });

  testBothThemes('an estimate from the cores is titled as the load', (
    tester,
    dark,
  ) async {
    await pumpSection<CpuInfo>(
      tester,
      const CpuInfo(usagePercent: 41, usageSource: CpuUsageSource.frequency),
      CpuPage(onBack: () {}, onOpenCores: () {}),
      dark: dark,
      sample: (c) => c.usage,
    );
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.title, const DeviceStringsPt().cpuLoadChart);
    expect(chart.semanticLabel, startsWith('Carga da CPU'));
  });

  testBothThemes('a usage measured from the kernel keeps the usage title', (
    tester,
    dark,
  ) async {
    await pumpSection<CpuInfo>(
      tester,
      const CpuInfo(usagePercent: 41, usageSource: CpuUsageSource.stat),
      CpuPage(onBack: () {}, onOpenCores: () {}),
      dark: dark,
      sample: (c) => c.usage,
    );
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.title, const DeviceStringsPt().cpuUsageChart);
  });

  testBothThemes('cores lists every core with its clock', (tester, dark) async {
    await pumpSection<CpuInfo>(
      tester,
      _cpu,
      CpuCoresPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text('Núcleo 0 · Cortex-X3'), findsOneWidget);
    expect(find.text('Núcleo 1'), findsOneWidget);
    expect(find.text('1,19 GHz'), findsOneWidget);
  });
}
