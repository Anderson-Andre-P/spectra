import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/l10n/app_language.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/core/theme/app_tokens.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/core/widgets/app_plot_card.dart';
import 'package:spectra/core/widgets/app_sparkline.dart';
import 'package:spectra/core/widgets/app_ring_gauge.dart';
import 'package:spectra/core/widgets/app_metric_tile.dart';
import 'package:spectra/core/widgets/app_gradient_scale.dart';
import 'package:spectra/core/widgets/app_equalizer.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';
import 'package:spectra/core/widgets/app_segment_bar.dart';
import 'package:spectra/features/device/application/dashboard_bloc.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/domain/entities/battery_info.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/dashboard_period.dart';
import 'package:spectra/features/device/domain/entities/device_info.dart';
import 'package:spectra/features/device/domain/entities/thermal_info.dart';
import 'package:spectra/features/device/domain/entities/display_info.dart';
import 'package:spectra/features/device/domain/entities/device_overview.dart';
import 'package:spectra/features/device/domain/entities/gpu_info.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/domain/entities/reading_sample.dart';
import 'package:spectra/features/device/domain/entities/storage_info.dart';
import 'package:spectra/features/device/domain/entities/system_info.dart';
import 'package:spectra/features/device/domain/reading_history.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_pt.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/hardware_page.dart';
import 'package:spectra/features/device/presentation/pages/overview_page.dart';
import 'package:spectra/features/device/presentation/widgets/device_hero_card.dart';

import '../../../helpers/pump_app.dart' show testBothThemes;

class _MockDashboard extends MockBloc<DashboardEvent, DashboardState>
    implements DashboardBloc {}

class _Fixed implements UseCase<DeviceOverview, NoParams> {
  _Fixed(this.value);

  final DeviceOverview value;

  @override
  Future<Result<DeviceOverview>> call(NoParams params) async => Success(value);
}

/// The phone of frame 30.
const _overview = DeviceOverview(
  device: DeviceInfo(
    model: 'Pixel 8 Pro',
    manufacturer: 'google',
    codename: 'husky',
  ),
  system: SystemInfo(androidVersion: '15', apiLevel: 35, uptimeMs: 302400000),
  cpu: CpuInfo(chipset: 'Tensor G3', coreCount: 9, usagePercent: 37),
  gpu: GpuInfo(renderer: 'Mali-G715', usagePercent: 24),
  memory: MemoryInfo(totalBytes: 11200000000, availableBytes: 6000000000),
  storage: StorageInfo(
    totalBytes: 256000000000,
    freeBytes: 114000000000,
    hasSdCard: true,
    sdTotalBytes: 64000000000,
    sdFreeBytes: 17000000000,
  ),
  battery: BatteryInfo(levelPercent: 82, status: 'discharging'),
);

/// 150 two-second slots (5 min) wavering between [lo] and [hi], ending on
/// [current].
ReadingSeries _series(double lo, double hi, double current) => ReadingSeries(
  points: [for (var i = 0; i < 149; i++) i.isEven ? lo : hi, current],
  current: current,
  min: lo,
  max: hi,
);

/// RAM is stored in percent of the 11.2 GB total.
double _ramPct(double gb) => gb / 11.2 * 100;

final _frame30 = DashboardState(
  series: {
    Reading.cpu: _series(19, 51, 37),
    Reading.gpu: _series(16, 31, 24),
    Reading.ram: _series(_ramPct(5.1), _ramPct(5.5), _ramPct(5.2)),
    Reading.battery: _series(82, 83, 82),
    Reading.cpuTemp: _series(34, 45, 41),
    Reading.batteryTemp: _series(31, 33, 32),
  },
);

/// Frame 32: one reading each, nothing to draw yet.
const _collecting = DashboardState(
  series: {
    Reading.cpu: ReadingSeries(points: [37], current: 37),
    Reading.gpu: ReadingSeries(points: [24], current: 24),
    Reading.ram: ReadingSeries(points: [46], current: 46),
    Reading.battery: ReadingSeries(points: [82], current: 82),
    Reading.cpuTemp: ReadingSeries(points: [41], current: 41),
    Reading.batteryTemp: ReadingSeries(points: [32], current: 32),
  },
);

const _pt = DeviceStringsPt();
const _dpt = DashboardStringsPt();

Future<_MockDashboard> _pump(
  WidgetTester tester, {
  DashboardState? state,
  DeviceOverview overview = _overview,
  bool dark = false,
  Locale locale = const Locale('pt', 'BR'),
  Size size = const Size(390, 844),
  double textScale = 1,
  bool scaled = false,
  ValueChanged<HardwarePart>? onOpen,
  VoidCallback? onOpenSettings,
  Widget? testsShortcut,
  Widget? networkTile,
  Widget? motionTile,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  Intl.defaultLocale = AppLanguage.fromLocale(locale).intlName;
  addTearDown(() => Intl.defaultLocale = null);
  final dashboard = _MockDashboard();
  whenListen(
    dashboard,
    const Stream<DashboardState>.empty(),
    initialState: state ?? _frame30,
  );
  Widget app(BuildContext _, Widget? _) => MaterialApp(
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    locale: locale,
    supportedLocales: AppLanguage.supportedLocales,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              SectionBloc<DeviceOverview>(_Fixed(overview))
                ..add(const SectionStarted()),
        ),
        BlocProvider<DashboardBloc>(create: (_) => dashboard),
      ],
      child: OverviewPage(
        onOpenSettings: onOpenSettings ?? () {},
        onOpen: onOpen ?? (_) {},
        testsShortcut: testsShortcut,
        networkTile: networkTile,
        motionTile: motionTile,
      ),
    ),
  );
  // `scaled` sizes the tokens for this screen, as the app does.
  await tester.pumpWidget(
    scaled
        ? ScreenUtilPlusInit(
            designSize: AppScreen.designSize,
            minTextAdapt: true,
            builder: app,
          )
        : Builder(builder: (context) => app(context, null)),
  );
  await tester.pump();
  await tester.pump();
  return dashboard;
}

void main() {
  testBothThemes('tapping 1 h asks the dashboard for the hour', (
    tester,
    dark,
  ) async {
    final bloc = await _pump(tester, dark: dark);
    await tester.tap(find.text('1 h'));
    verify(
      () => bloc.add(const DashboardPeriodChanged(DashboardPeriod.oneHour)),
    ).called(1);
  });

  testBothThemes('an empty dashboard and phone show dashes', (
    tester,
    dark,
  ) async {
    await _pump(
      tester,
      dark: dark,
      state: const DashboardState(),
      overview: const DeviceOverview(device: DeviceInfo(model: 'X')),
    );
    expect(tester.takeException(), isNull);
    expect(find.text(DeviceStrings.unavailable), findsWidgets);
  });

  testWidgets('the gear opens the settings', (tester) async {
    var opened = 0;
    await _pump(tester, onOpenSettings: () => opened++);
    await tester.tap(find.byTooltip(_pt.settings));
    expect(opened, 1);
  });

  testWidgets('the gear answers to its whole 44 px target', (tester) async {
    var opened = 0;
    await _pump(tester, onOpenSettings: () => opened++);
    final target = tester.getRect(find.byTooltip(_pt.settings));
    expect(target.size, const Size(44, 44));
    // The outer 2 px around the drawn 40 circle, on every side.
    for (final at in [
      Offset(target.right - 1, target.center.dy),
      Offset(target.left + 1, target.center.dy),
      Offset(target.center.dx, target.top + 1),
      Offset(target.center.dx, target.bottom - 1),
    ]) {
      await tester.tapAt(at);
    }
    expect(opened, 4);
  });

  group('redesigned blocks', () {
    const rich = DeviceOverview(
      device: DeviceInfo(model: 'Pixel 8 Pro'),
      cpu: CpuInfo(usagePercent: 37),
      gpu: GpuInfo(renderer: 'Mali-G715', usagePercent: 24),
      memory: MemoryInfo(totalBytes: 10000000000, availableBytes: 6000000000),
      battery: BatteryInfo(levelPercent: 82),
      thermal: ThermalInfo(status: 'moderate'),
      display: DisplayInfo(
        widthPx: 1344,
        heightPx: 2992,
        refreshRateHz: 120,
        brightnessPercent: 50,
      ),
    );

    testBothThemes('the phone card has a ring each for CPU, RAM and battery', (
      tester,
      dark,
    ) async {
      await _pump(tester, dark: dark, overview: rich);
      final rings = tester
          .widgetList<AppRingGauge>(find.byType(AppRingGauge))
          .toList();
      expect(rings.map((r) => r.value), [.37, .4, .82]);
      expect(rings.map((r) => r.label), ['37%', '40%', '82%']);
      expect(rings.map((r) => r.color), [
        AppHeroInk.ringBlue,
        AppHeroInk.ringMint,
        AppHeroInk.ringAmber,
      ]);
      expect(find.text(_pt.ramLabel.toUpperCase()), findsWidgets);
    });

    testBothThemes('a reading the phone does not give leaves its ring empty', (
      tester,
      dark,
    ) async {
      await _pump(
        tester,
        dark: dark,
        overview: const DeviceOverview(device: DeviceInfo(model: 'X')),
      );
      final rings = tester
          .widgetList<AppRingGauge>(find.byType(AppRingGauge))
          .toList();
      expect(rings.map((r) => r.value), [null, null, null]);
      expect(rings.map((r) => r.label), ['—', '—', '—']);
    });

    testBothThemes('the thermal state is a pill on the phone card', (
      tester,
      dark,
    ) async {
      await _pump(tester, dark: dark, overview: rich);
      final pill = tester.widget<DeviceHeroPill>(
        find.byKey(DeviceHeroCard.statusKey),
      );
      expect(pill.label, _pt.thermalModerate);
      expect(pill.tone, AppTone.alert);
    });

    testBothThemes('the temperature tile puts the CPU on the scale', (
      tester,
      dark,
    ) async {
      final opened = <HardwarePart>[];
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(390, 1800),
        onOpen: opened.add,
      );
      final tile = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.thermalCardKey),
      );
      expect(tile.style, AppMetricTileStyle.dashboard);
      expect(tile.value, '41');
      expect(tile.unit, '°C');
      expect(tile.caption, 'CPU 41 °C · ${_pt.thermalModerate}');
      final scale = tester.widget<AppGradientScale>(
        find.byType(AppGradientScale),
      );
      // 41 °C between 20 and 80.
      expect(scale.position, closeTo(21 / 60, .001));
      await tester.tap(find.byKey(OverviewPage.thermalCardKey));
      expect(opened, [HardwarePart.thermal]);
    });

    testBothThemes('the temperature falls back to the battery, and says so', (
      tester,
      dark,
    ) async {
      await _pump(
        tester,
        dark: dark,
        size: const Size(390, 1800),
        state: DashboardState(
          series: {Reading.batteryTemp: _series(31, 33, 32)},
        ),
      );
      final tile = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.thermalCardKey),
      );
      expect(tile.value, '32');
      expect(tile.caption, '${_pt.battery} 32 °C');
    });

    testBothThemes('the GPU tile draws the latest readings as an equaliser', (
      tester,
      dark,
    ) async {
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(390, 1800),
      );
      final tile = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.gpuCardKey),
      );
      expect(tile.value, '24');
      expect(tile.caption, startsWith('Mali-G715'));
      expect(tile.caption, contains('mín. 16 % · máx. 31 %'));
      final bars = tester
          .widgetList<FractionallySizedBox>(find.byKey(AppEqualizer.barKey))
          .toList();
      expect(bars, isNotEmpty);
      // The newest reading is the last bar.
      expect(bars.last.heightFactor, closeTo(.24, .001));
    });

    testBothThemes('a GPU the phone never gives says so and draws no bars', (
      tester,
      dark,
    ) async {
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(390, 1800),
        state: const DashboardState(
          series: {Reading.gpu: ReadingSeries(points: [])},
          unavailable: {Reading.gpu},
        ),
      );
      final tile = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.gpuCardKey),
      );
      expect(tile.value, DeviceStrings.unavailable);
      expect(tile.visual, isNull);
      expect(tile.caption, contains(_dpt.unavailableHere));
    });

    testBothThemes('the display tile shows the refresh rate, size and '
        'brightness', (tester, dark) async {
      final opened = <HardwarePart>[];
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(390, 1800),
        onOpen: opened.add,
      );
      final tile = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.displayTileKey),
      );
      expect(tile.value, '120');
      expect(tile.unit, 'Hz');
      expect(tile.caption, '1344 × 2992 · 50%');
      await tester.tap(find.byKey(OverviewPage.displayTileKey));
      expect(opened, [HardwarePart.display]);
    });

    testBothThemes('a phone with no display shows no display tile', (
      tester,
      dark,
    ) async {
      await _pump(tester, dark: dark, size: const Size(390, 1400));
      expect(find.byKey(OverviewPage.displayTileKey), findsNothing);
    });

    testBothThemes('the CPU card reads the period: value, range, chip', (
      tester,
      dark,
    ) async {
      final opened = <HardwarePart>[];
      await _pump(
        tester,
        dark: dark,
        overview: const DeviceOverview(
          cpu: CpuInfo(
            coreCount: 2,
            cores: [
              CpuCore(index: 0, maxKhz: 2000000, curKhz: 2000000),
              CpuCore(index: 1, maxKhz: 2000000, curKhz: 1000000),
            ],
          ),
        ),
        size: const Size(390, 1800),
        onOpen: opened.add,
      );
      final card = tester.widget<AppPlotCard>(
        find.byKey(OverviewPage.cpuCardKey),
      );
      expect(card.title, '${_pt.cpu} · 5 min');
      expect(card.fill, isTrue);
      expect(card.grid, isFalse);
      expect(card.notice, isNull);
      expect(card.series.single.points, hasLength(150));
      expect(find.text('37'), findsOneWidget);
      expect(find.text('mín. 19 % · máx. 51 %'), findsOneWidget);
      // The mean clock and the cores, in the chip.
      expect(find.text('1,50 GHz · 2 núcleos'), findsOneWidget);
      await tester.tap(find.byKey(OverviewPage.cpuCardKey));
      expect(opened, [HardwarePart.cpu]);
    });

    testBothThemes('a CPU estimated from the cores is titled its load, and '
        'the title follows the period', (tester, dark) async {
      await _pump(
        tester,
        dark: dark,
        size: const Size(390, 1800),
        state: DashboardState(
          period: DashboardPeriod.oneHour,
          series: {Reading.cpu: _series(19, 51, 37)},
          cpuUsageSource: CpuUsageSource.frequency,
        ),
      );
      final card = tester.widget<AppPlotCard>(
        find.byKey(OverviewPage.cpuCardKey),
      );
      expect(card.title, '${_pt.cpuLoadChart} · 1 h');
    });

    testBothThemes('the CPU card collects while it has too few readings', (
      tester,
      dark,
    ) async {
      await _pump(
        tester,
        dark: dark,
        size: const Size(390, 1800),
        state: _collecting,
      );
      expect(
        tester.widget<AppPlotCard>(find.byKey(OverviewPage.cpuCardKey)).notice,
        _dpt.collecting,
      );
    });

    testBothThemes('the CPU card says it is unavailable when the phone never '
        'gives it', (tester, dark) async {
      await _pump(
        tester,
        dark: dark,
        size: const Size(390, 1800),
        state: const DashboardState(
          series: {Reading.cpu: ReadingSeries(points: [])},
          unavailable: {Reading.cpu},
        ),
      );
      final card = tester.widget<AppPlotCard>(
        find.byKey(OverviewPage.cpuCardKey),
      );
      expect(card.notice, _dpt.unavailableHere);
      expect(card.semanticLabel, '${_pt.cpu}, ${_dpt.unavailableHere}');
    });

    testBothThemes('storage shows the internal bar and the SD card under '
        'it, or that there is none', (tester, dark) async {
      final opened = <HardwarePart>[];
      await _pump(
        tester,
        dark: dark,
        size: const Size(390, 1800),
        onOpen: opened.add,
      );
      final tile = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.internalCardKey),
      );
      expect(tile.label, _pt.storage);
      expect(tile.value, '142');
      expect(tile.unit, 'GB');
      expect(
        tester
            .widget<AppSegmentBar>(find.byKey(OverviewPage.storageBarKey))
            .total,
        256000000000,
      );
      final sd = tester.widget<AppSegmentBar>(
        find.byKey(OverviewPage.sdBarKey),
      );
      expect(sd.total, 64000000000);
      expect(sd.segments.single.value, 47000000000);
      expect(find.byKey(OverviewPage.sdCardKey), findsOneWidget);
      await tester.tap(find.byKey(OverviewPage.internalCardKey));
      expect(opened, [HardwarePart.storage]);
    });

    testBothThemes('a phone without an SD card says so', (tester, dark) async {
      await _pump(
        tester,
        dark: dark,
        size: const Size(390, 1800),
        overview: const DeviceOverview(
          storage: StorageInfo(
            totalBytes: 256000000000,
            freeBytes: 114000000000,
          ),
        ),
      );
      expect(find.text(_dpt.noSdCard), findsOneWidget);
      expect(
        tester
            .widget<AppSegmentBar>(find.byKey(OverviewPage.sdBarKey))
            .segments,
        isEmpty,
      );
    });

    testBothThemes('RAM is in bytes and the battery in percent, each with '
        'its period range', (tester, dark) async {
      await _pump(tester, dark: dark, size: const Size(390, 1800));
      final ram = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.ramTileKey),
      );
      expect(ram.value, '5,2');
      expect(ram.unit, 'GB');
      expect(ram.caption, 'mín. 5,1 · máx. 5,5 GB');
      expect(ram.visual, isA<AppSparkline>());
      final battery = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.batteryTileKey),
      );
      expect(battery.value, '82');
      expect(battery.unit, '%');
      expect(battery.caption, 'mín. 82 % · máx. 83 %');
    });

    testBothThemes('the network and motion tiles sit in their cells; the '
        'display shares a row with motion', (tester, dark) async {
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(390, 1800),
        networkTile: const SizedBox(key: ValueKey('net'), height: 40),
        motionTile: const SizedBox(key: ValueKey('motion'), height: 40),
      );
      final gpu = tester.getRect(find.byKey(OverviewPage.gpuCardKey));
      final net = tester.getRect(find.byKey(const ValueKey('net')));
      expect(net.left, greaterThan(gpu.right));
      expect(net.top, closeTo(gpu.top, .01));
      final display = tester.getRect(find.byKey(OverviewPage.displayTileKey));
      final motion = tester.getRect(find.byKey(const ValueKey('motion')));
      expect(motion.left, greaterThan(display.right));
      expect(motion.top, closeTo(display.top, .01));
    });

    testBothThemes('the tests shortcut sits last, under the RAM and battery '
        'row', (tester, dark) async {
      const slot = SizedBox(key: ValueKey('slot'), height: 80);
      await _pump(
        tester,
        dark: dark,
        size: const Size(390, 2200),
        testsShortcut: slot,
      );
      final slotRect = tester.getRect(find.byKey(const ValueKey('slot')));
      final battery = tester.getRect(find.byKey(OverviewPage.batteryTileKey));
      expect(slotRect.top, greaterThan(battery.bottom));
      expect(
        slotRect.width,
        battery.right -
            tester.getRect(find.byKey(OverviewPage.ramTileKey)).left,
      );
    });

    testBothThemes('text scale 2.0 on a small phone does not overflow', (
      tester,
      dark,
    ) async {
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(360, 640),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      for (final key in [
        OverviewPage.thermalCardKey,
        OverviewPage.gpuCardKey,
        OverviewPage.ramTileKey,
      ]) {
        await tester.scrollUntilVisible(find.byKey(key), 200);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
