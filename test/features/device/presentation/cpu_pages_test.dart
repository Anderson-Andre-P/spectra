import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_bar_meter.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_plot_card.dart';
import 'package:spectra/core/widgets/app_hero_card.dart';
import 'package:spectra/core/widgets/app_range_bar.dart';
import 'package:spectra/features/device/application/dashboard_bloc.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/reading_sample.dart';
import 'package:spectra/features/device/domain/reading_history.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_pt.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/cpu_cores_page.dart';
import 'package:spectra/features/device/presentation/pages/cpu_page.dart';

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
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.title, 'Uso da CPU · 60 s');
    expect(chart.series.single.shade, AppChartShade.primary);
    expect(find.text('mín. 38 % · máx. 38 % · últimos 60 s'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppPlotCard), matching: find.text('%')),
      findsOneWidget,
    );
    expect(chart.notice, 'Coletando dados…');

    final link = find.text(const DeviceStringsPt().perCoreFrequency);
    await tester.ensureVisible(link);
    await tester.pump();
    await tester.tap(link);
    expect(cores, 1);
  });

  testBothThemes('the cores are slim bars with the load above and the index '
      'and clock below, in the colour of their cluster', (tester, dark) async {
    await pumpSection<CpuInfo>(
      tester,
      _cpu,
      CpuPage(onBack: () {}, onOpenCores: () {}),
      dark: dark,
    );
    final meter = tester.widget<AppBarMeter>(find.byType(AppBarMeter));
    expect(meter.gradient, isTrue);
    expect(meter.labels, ['C0', 'C1', 'C2']);
    expect(meter.subLabels, ['2,91', '1,19', '2,37']);
    expect(meter.topLabels, ['100', '50', '100']);
    // Two tiers: the fast core is the performance one, the rest efficiency.
    expect(meter.accents, [AppAccent.blue, AppAccent.green, AppAccent.green]);
  });

  group('the temperature box on the hero', () {
    Future<void> pumpWith(
      WidgetTester tester,
      bool dark,
      Map<Reading, ReadingSeries> series,
    ) => pumpSection<CpuInfo>(
      tester,
      _cpu,
      CpuPage(onBack: () {}, onOpenCores: () {}),
      dark: dark,
      dashboard: DashboardState(series: series),
    );

    testBothThemes('shows the CPU temperature', (tester, dark) async {
      await pumpWith(tester, dark, {
        Reading.cpuTemp: const ReadingSeries(points: [], current: 41.2),
        Reading.batteryTemp: const ReadingSeries(points: [], current: 30),
      });
      final box = tester.widget<AppHeroStatBox>(find.byType(AppHeroStatBox));
      expect(box.label, 'Temp');
      expect(box.value, '41°C');
    });

    testBothThemes('falls back to the battery when the phone hides the CPU '
        'sensor, and says so', (tester, dark) async {
      await pumpWith(tester, dark, {
        Reading.batteryTemp: const ReadingSeries(points: [], current: 25.4),
      });
      final box = tester.widget<AppHeroStatBox>(find.byType(AppHeroStatBox));
      expect(box.label, const DeviceStringsPt().battery);
      expect(box.value, '25°C');
    });

    testBothThemes('is left out when the phone gives neither', (
      tester,
      dark,
    ) async {
      await pumpWith(tester, dark, const {});
      expect(find.byType(AppHeroStatBox), findsNothing);
    });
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
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.title, '${const DeviceStringsPt().cpuLoadChart} · 60 s');
    expect(chart.semanticLabel, startsWith('Carga da CPU'));
  });

  testBothThemes('only the app\'s own use is titled and captioned as such', (
    tester,
    dark,
  ) async {
    await pumpSection<CpuInfo>(
      tester,
      const CpuInfo(usagePercent: 4, usageSource: CpuUsageSource.process),
      CpuPage(onBack: () {}, onOpenCores: () {}),
      dark: dark,
      sample: (c) => c.usagePercent,
    );
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.title, '${const DeviceStringsPt().cpuOwnChart} · 60 s');
    expect(
      find.textContaining(const DeviceStringsPt().cpuOwnCaption),
      findsOneWidget,
    );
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
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.title, '${const DeviceStringsPt().cpuUsageChart} · 60 s');
  });

  group('a cpu the platform gives no usage for', () {
    // Core speeds are there, but native measured nothing and named no
    // source (an emulator's 1-2 kHz limits): no estimate is made in Dart.
    const noUsage = CpuInfo(
      cores: [CpuCore(index: 0, maxKhz: 2000, curKhz: 2000)],
    );

    Future<AppPlotCard> readTimes(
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
      return tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    }

    testBothThemes('shows no value from the core speeds', (tester, dark) async {
      final chart = await readTimes(tester, 1, dark);
      // The hero's value is a dash, not a load made of the core speeds.
      expect(
        tester.widget<AppHeroCard>(find.byType(AppHeroCard)).value,
        DeviceStrings.unavailable,
      );
      // One read never decides: still collecting.
      expect(chart.notice, const DeviceStringsPt().collectingData);
    });

    testBothThemes('says it is unavailable once two reads gave nothing, as '
        'the Home does', (tester, dark) async {
      final chart = await readTimes(tester, 2, dark);
      expect(chart.notice, const DashboardStringsPt().unavailableHere);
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
    // One read: the usage card stands in for the clusters.
    expect(
      tester.widget<AppPlotCard>(find.byType(AppPlotCard)).title,
      'Uso da CPU · 60 s',
    );
    tester
        .element(find.byType(CpuPage))
        .read<SectionBloc<CpuInfo>>()
        .add(const SectionTicked());
    await tester.pump();
    await tester.pump();
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.title, '${const DeviceStringsPt().loadByCluster} · 60 s');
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
    for (final core in ['C0', 'C1', 'C2']) {
      expect(find.text(core), findsOneWidget, reason: core);
    }
    // The core's make is the cluster's, said once in its header.
    expect(find.text('Cortex-X3'), findsOneWidget);
    expect(find.text('1,19 GHz'), findsOneWidget);
    // Two tiers, each a card of its own, with its top speed and the speed
    // of each core against it.
    expect(find.text('Desempenho'), findsOneWidget);
    expect(find.text('Eficiência'), findsOneWidget);
    expect(find.text('máx. 2,91 GHz'), findsOneWidget);
    expect(find.text('máx. 2,37 GHz'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    final bars = tester
        .widgetList<AppRangeBar>(find.byType(AppRangeBar))
        .toList();
    expect(bars, hasLength(3));
    expect(bars.every((b) => b.thick && b.gradient), isTrue);
  });

  testBothThemes('cores sums the clusters up in the hero and the specs', (
    tester,
    dark,
  ) async {
    await pumpSection<CpuInfo>(
      tester,
      _cpu,
      CpuCoresPage(onBack: () {}),
      dark: dark,
    );
    final hero = tester.widget<AppHeroCard>(find.byType(AppHeroCard));
    expect(hero.value, '2');
    expect(hero.unit, 'clusters');
    expect(hero.detail, '1 + 2');
    // The average of the three speeds against their tops: 83%.
    final box = tester.widget<AppHeroStatBox>(find.byType(AppHeroStatBox));
    expect(box.label, 'Média');
    expect(box.value, '83%');
    expect(find.text('3 de 3'), findsOneWidget);
    expect(find.text('400–2.910 MHz'), findsOneWidget);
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
    expect(tester.widget<AppRangeBar>(find.byType(AppRangeBar)).value, isNull);
    expect(find.text('0 de 1'), findsOneWidget);
  });
}
