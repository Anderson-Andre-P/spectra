import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_bar_meter.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_hero_card.dart';
import 'package:spectra/core/widgets/app_range_bar.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_pt.dart';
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
      sample: (c) => c.usagePercent,
    );
    // The chipset heads the hero, which carries the live load.
    expect(find.text('TENSOR G3'), findsOneWidget);
    expect(find.byKey(AppHeroCard.liveKey), findsOneWidget);
    expect(find.text('3 (1 + 2)'), findsOneWidget);
    // One range per cluster: the fast core, then the two slower ones.
    expect(find.text('mín. 400 MHz · máx. 2,91 GHz'), findsOneWidget);
    expect(find.text('mín. 400 MHz · máx. 2,37 GHz'), findsOneWidget);
    // Performance (1), then efficiency (2): coloured bars, one per core.
    expect(find.byKey(AppBarMeter.barKey), findsNWidgets(3));
    expect(find.text('Desempenho · 1'), findsOneWidget);
    expect(find.text('Eficiência · 2'), findsOneWidget);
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

    final link = find.text(const DeviceStringsPt().perCoreFrequency);
    await tester.ensureVisible(link);
    await tester.pump();
    await tester.tap(link);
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
      sample: (c) => c.usagePercent,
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
      sample: (c) => c.usagePercent,
    );
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.title, const DeviceStringsPt().cpuUsageChart);
  });

  group('a cpu the platform gives no usage for', () {
    // Core speeds are there, but native measured nothing and named no
    // source (an emulator's 1-2 kHz limits): no estimate is made in Dart.
    const noUsage = CpuInfo(
      cores: [CpuCore(index: 0, maxKhz: 2000, curKhz: 2000)],
    );

    Future<AppChartCard> readTimes(
      WidgetTester tester,
      int reads,
      bool dark,
    ) async {
      await pumpSection<CpuInfo>(
        tester,
        noUsage,
        CpuPage(onBack: () {}, onOpenCores: () {}),
        dark: dark,
        sample: (c) => c.usagePercent,
      );
      for (var i = 1; i < reads; i++) {
        tester
            .element(find.byType(CpuPage))
            .read<SectionBloc<CpuInfo>>()
            .add(const SectionTicked());
        await tester.pump();
        await tester.pump();
      }
      return tester.widget<AppChartCard>(find.byType(AppChartCard));
    }

    testBothThemes('shows no value from the core speeds', (tester, dark) async {
      final chart = await readTimes(tester, 1, dark);
      expect(chart.value, DeviceStrings.unavailable);
      expect(chart.unit, isNull);
      // One read never decides: still collecting.
      expect(chart.collectingLabel, const DeviceStringsPt().collectingData);
    });

    testBothThemes('says it is unavailable once two reads gave nothing, as '
        'the Home does', (tester, dark) async {
      final chart = await readTimes(tester, 2, dark);
      expect(chart.value, DeviceStrings.unavailable);
      expect(chart.collectingLabel, const DashboardStringsPt().unavailableHere);
      expect(chart.semanticLabel, 'Uso da CPU, Indisponível neste aparelho');
      expect(find.text('Indisponível neste aparelho'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testBothThemes('plots the load of each cluster once there are two reads', (
    tester,
    dark,
  ) async {
    await pumpSection<CpuInfo>(
      tester,
      _cpu,
      CpuPage(onBack: () {}, onOpenCores: () {}),
      dark: dark,
      sample: (c) => c.usagePercent,
      lanes: [(c) => c.groupLoadPercent(0), (c) => c.groupLoadPercent(1)],
    );
    expect(find.byType(AppChartCard), findsOneWidget);
    tester
        .element(find.byType(CpuPage))
        .read<SectionBloc<CpuInfo>>()
        .add(const SectionTicked());
    await tester.pump();
    await tester.pump();
    final chart = tester
        .widgetList<AppChartCard>(find.byType(AppChartCard))
        .firstWhere((c) => c.title == const DeviceStringsPt().loadByCluster);
    expect(chart.series.map((s) => s.accent), [
      AppAccent.blue,
      AppAccent.green,
    ]);
    expect(chart.series.first.points, hasLength(2));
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
    // Two tiers, each a card of its own, with the speed against the top.
    expect(find.text('DESEMPENHO'), findsOneWidget);
    expect(find.text('EFICIÊNCIA'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.byKey(AppRangeBar.fillKey), findsNWidgets(3));
  });

  testBothThemes('cores shows an offline core as such', (tester, dark) async {
    await pumpSection<CpuInfo>(
      tester,
      const CpuInfo(
        cores: [CpuCore(index: 0, online: false, maxKhz: 2000, curKhz: 0)],
      ),
      CpuCoresPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text(const DeviceStringsPt().coreOffline), findsOneWidget);
    expect(find.text(DeviceStrings.unavailable), findsOneWidget);
  });
}
