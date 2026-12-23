import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_status_pill.dart';
import 'package:spectra/core/widgets/app_ring_gauge.dart';
import 'package:spectra/core/widgets/app_metric_tile.dart';
import 'package:spectra/core/widgets/app_gradient_scale.dart';
import 'package:spectra/core/widgets/app_equalizer.dart';
import 'package:spectra/core/widgets/app_icon_box.dart';
import 'package:spectra/core/widgets/app_segment_bar.dart';
import 'package:spectra/core/widgets/app_segmented_control.dart';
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
import 'package:spectra/features/device/presentation/dashboard_strings_en.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_es.dart';
import 'package:spectra/features/device/presentation/dashboard_strings_pt.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_en.dart';
import 'package:spectra/features/device/presentation/device_strings_es.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/hardware_page.dart';
import 'package:spectra/features/device/presentation/pages/overview_page.dart';
import 'package:spectra/features/device/presentation/widgets/device_hero_card.dart';

import '../../../helpers/blue_chart.dart';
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

Finder _chart(String title) =>
    find.byWidgetPredicate((w) => w is AppChartCard && w.title == title);

final _internal = find.byKey(OverviewPage.internalCardKey);
final _sd = find.byKey(OverviewPage.sdCardKey);

/// The header of the Home below the 44 px status bar, which the test view
/// does not have; the margin is 24 and the grid has two 165 columns.
const _frame = (
  title: Rect.fromLTWH(24, 12, 95, 31),
  gear: Rect.fromLTWH(326, 16, 40, 40),
  left: 24.0,
  right: 201.0,
  half: 165.0,
  full: 342.0,
);

Future<void> _loadInter() async {
  final inter = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
  }
  await inter.load();
}

void main() {
  test('writes the subtitle and the hero line', () {
    expect(
      OverviewPage.subtitle(_pt, _overview),
      'Pixel 8 Pro · Android 15 · ligado há 3 d 12 h',
    );
    expect(
      OverviewPage.heroDetails(_pt, _overview),
      'Google · husky · Tensor G3 · 9 núcleos',
    );
  });

  test('copes with a phone that reports nothing', () {
    const empty = DeviceOverview();
    expect(OverviewPage.heroDetails(_pt, empty), isEmpty);
    expect(
      OverviewPage.subtitle(_pt, empty),
      contains(DeviceStrings.unavailable),
    );
  });

  group('tests shortcut slot (frame 37)', () {
    const slotKey = ValueKey('slot');
    const slot = SizedBox(key: slotKey, height: 83);

    for (final dark in [false, true]) {
      testWidgets('sits below the grid, 14 under the last row, '
          'in the 24 margin (${dark ? 'dark' : 'light'})', (tester) async {
        await _pump(tester, dark: dark, testsShortcut: slot);
        final target = find.byKey(slotKey);
        await tester.scrollUntilVisible(target, 200);
        final rect = tester.getRect(target);
        expect(rect.top, greaterThan(tester.getRect(_sd).bottom));
        expect(rect.top - tester.getRect(_sd).bottom, 14);
        expect(rect.left, 24);
        expect(rect.width, 342);
        expect(
          rect.top,
          greaterThan(tester.getRect(_chart(_pt.temperature)).bottom),
        );
      });
    }

    testWidgets('without a slot nothing is added', (tester) async {
      await _pump(tester);
      expect(find.byKey(slotKey), findsNothing);
    });
  });

  group('layout', () {
    setUpAll(_loadInter);

    // `scaled`: sized as the app sizes a 390 x 844 phone, the design's size,
    // so every token resolves to its design number.
    for (final (dark, scaled) in [
      (false, false),
      (true, false),
      (false, true),
      (true, true),
    ]) {
      testWidgets('every block sits in the margin and the grid '
          '(${dark ? 'dark' : 'light'}${scaled ? ', scaled' : ''})', (
        tester,
      ) async {
        if (scaled) {
          addTearDown(
            () => ScreenUtilPlus.configure(
              data: const MediaQueryData(size: AppScreen.designSize),
              designSize: AppScreen.designSize,
            ),
          );
        }
        await _pump(
          tester,
          dark: dark,
          scaled: scaled,
          size: const Size(390, 1400),
        );
        Rect rect(Finder f) => tester.getRect(f);
        final gear = find.byTooltip(_pt.settings);
        // The gear's 44 target is centred on the drawn 40 circle.
        final target = rect(gear);
        expect(
          Rect.fromCenter(center: target.center, width: 40, height: 40),
          _frame.gear,
        );
        expect(rect(find.text('Spectra')).topLeft, _frame.title.topLeft);
        expect(rect(find.text('Spectra')).height, _frame.title.height);
        // Inter is loaded: the title is as wide as the frame's.
        expect(
          rect(find.text('Spectra')).width,
          closeTo(_frame.title.width, 1),
        );
        // Header, phone card, selector and the CPU chart share the margin,
        // one under the other.
        final blocks = [
          rect(find.byType(DeviceHeroCard)),
          rect(find.byKey(AppSegmentedControl.trackKey)),
          rect(_chart(_pt.cpu)),
        ];
        for (final r in blocks) {
          expect(r.left, _frame.left);
          expect(r.width, _frame.full);
        }
        for (var i = 1; i < blocks.length; i++) {
          expect(blocks[i].top, greaterThan(blocks[i - 1].bottom));
        }
        // The grid: two columns, the same height in a row.
        for (final (l, r) in [
          (_chart(_pt.gpu), _chart(_pt.temperature)),
          (_chart(_pt.ramLabel), _chart(_pt.battery)),
          (_internal, find.byKey(OverviewPage.thermalCardKey)),
        ]) {
          expect(rect(l).left, _frame.left);
          expect(rect(l).width, _frame.half);
          expect(rect(r).left, _frame.right);
          expect(rect(r).width, _frame.half);
          expect(rect(l).top, rect(r).top);
        }
        expect(
          rect(_chart(_pt.gpu)).height,
          rect(_chart(_pt.temperature)).height,
        );
        expect(
          rect(_chart(_pt.ramLabel)).height,
          rect(_chart(_pt.battery)).height,
        );
      });
    }
  });

  testBothThemes('shows the cards in the grid order with 5 min chosen', (
    tester,
    dark,
  ) async {
    await _pump(tester, dark: dark, size: const Size(390, 1100));
    // The CPU takes the row; then the pairs of the grid.
    expect(
      tester.getTopLeft(_chart(_pt.gpu)).dy,
      greaterThan(tester.getBottomLeft(_chart(_pt.cpu)).dy),
    );
    final order = [
      _chart(_pt.gpu),
      _chart(_pt.temperature),
      _chart(_pt.ramLabel),
      _chart(_pt.battery),
      _internal,
      find.byKey(OverviewPage.thermalCardKey),
    ];
    final places = [for (final f in order) tester.getTopLeft(f)];
    for (var i = 0; i < places.length; i += 2) {
      expect(places[i].dy, places[i + 1].dy, reason: 'row ${i ~/ 2}');
      expect(places[i].dx, lessThan(places[i + 1].dx));
      if (i > 0) expect(places[i].dy, greaterThan(places[i - 2].dy));
    }
    final selector = tester.widget<AppSegmentedControl<DashboardPeriod>>(
      find.byType(AppSegmentedControl<DashboardPeriod>),
    );
    expect(selector.selected, DashboardPeriod.fiveMinutes);
    expect(selector.framed, isTrue);
    expect(selector.options.map((o) => o.$2), [
      '1 min',
      '5 min',
      '30 min',
      '1 h',
    ]);
  });

  testBothThemes('the cards read the dashboard as frame 30 writes it', (
    tester,
    dark,
  ) async {
    await _pump(tester, dark: dark, size: const Size(390, 1100));
    AppChartCard card(String title) => tester.widget(_chart(title));
    expect(card(_pt.cpu).value, '37');
    expect(card(_pt.cpu).unit, '%');
    expect(card(_pt.cpu).caption, 'mín. 19 % · máx. 51 %');
    expect(card(_pt.cpu).startLabel, '−5 min');
    expect(card(_pt.cpu).endLabel, 'agora');
    expect(card(_pt.cpu).maxY, 100);
    expect(card(_pt.gpu).caption, 'mín. 16 % · máx. 31 %');
    expect(card(_pt.ramLabel).value, '5,2');
    expect(card(_pt.ramLabel).unit, 'GB');
    expect(card(_pt.ramLabel).caption, 'mín. 5,1 · máx. 5,5 GB');
    expect(card(_pt.battery).caption, 'mín. 82 % · máx. 83 %');
    final temp = card(_pt.temperature);
    expect(temp.value, '41');
    expect(temp.unit, '°C');
    expect(temp.caption, 'mín. 34 °C · máx. 45 °C');
    expect(temp.series.map((s) => (s.legend, s.shade)), [
      ('CPU', AppChartShade.primary),
      ('Bateria', AppChartShade.secondary),
    ]);
    expect(card(_pt.cpu).semanticLabel, 'CPU, 37 %, últimos 5 min');
    for (final t in [_pt.cpu, _pt.ramLabel, _pt.temperature]) {
      expect(card(t).collectingLabel, isNull);
    }
    final internal = tester.widget<AppChartCard>(_internal);
    expect(internal.title, _dpt.internalStorage);
    expect(internal.value, '142');
    expect(internal.unit, 'GB');
    expect(internal.caption, 'de 256 GB · 114 GB livres');
    expect(
      internal.semanticLabel,
      'Interno, 142 GB, de 256 GB · 114 GB livres',
    );
    final sd = tester.widget<AppChartCard>(_sd);
    expect(sd.title, _pt.sdCard);
    expect(sd.value, '47,0');
    expect(sd.unit, 'GB');
    expect(sd.caption, 'de 64 GB · 17,0 GB livres');
    expect(sd.semanticLabel, 'Cartão SD, 47,0 GB, de 64 GB · 17,0 GB livres');
  });

  testBothThemes('every chart of the Home is drawn in the primary blue', (
    tester,
    dark,
  ) async {
    await _pump(tester, dark: dark, size: const Size(390, 1100));
    for (final title in [_pt.cpu, _pt.gpu, _pt.ramLabel, _pt.battery]) {
      expect(
        expectBlueChart(tester, _chart(title), dark: dark),
        hasLength(1),
        reason: title,
      );
    }
    // The temperature's two lines are both blue, told apart by shade.
    final c = dark ? AppColors.dark : AppColors.light;
    expect(expectBlueChart(tester, _chart(_pt.temperature), dark: dark), [
      c.primary,
      c.chartSecondary,
    ]);
  });

  testBothThemes('the storage cards are styled like the charts', (
    tester,
    dark,
  ) async {
    final c = dark ? AppColors.dark : AppColors.light;
    await _pump(tester, dark: dark, size: const Size(390, 1100));
    for (final (card, icon, title) in [
      (_internal, HardwarePart.storage.icon, 'INTERNO'),
      (_sd, Icons.sd_card, 'CARTÃO SD'),
    ]) {
      // The same header as the five charts: solid blue badge, white icon.
      final badge = tester.widget<AppIconBox>(
        find.descendant(of: card, matching: find.byType(AppIconBox)),
      );
      expect(badge.solid, isTrue);
      expect(badge.tone, AppTone.primary);
      expect(
        tester
            .widget<Icon>(
              find.descendant(of: card, matching: find.byIcon(icon)),
            )
            .color,
        c.onPrimary,
      );
      final heading = find.descendant(of: card, matching: find.text(title));
      expect(heading, findsOneWidget);
      // Whole, on one line, at the size of the other titles.
      final paragraph = tester.renderObject<RenderParagraph>(heading);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(
        tester.getSize(heading).height,
        tester
            .getSize(
              find.descendant(
                of: _chart(_pt.temperature),
                matching: find.text('TEMPERATURA'),
              ),
            )
            .height,
      );
      expect(tester.widget<AppChartCard>(card).compact, isTrue);
    }
    // Stacked with the grid's gap, together as tall as the thermal scale
    // over the GPU equaliser beside them.
    final internal = tester.getRect(_internal);
    final sd = tester.getRect(_sd);
    final thermal = tester.getRect(find.byKey(OverviewPage.thermalCardKey));
    final gpu = tester.getRect(find.byKey(OverviewPage.gpuCardKey));
    expect(internal.height, sd.height);
    expect(sd.top - internal.bottom, AppSpacing.mdPlus);
    expect(internal.top, thermal.top);
    expect(sd.bottom, gpu.bottom);
    // The used / free segment bars, in blue.
    for (final (card, bar, used, total) in [
      (_internal, OverviewPage.storageBarKey, 142e9, 256e9),
      (_sd, OverviewPage.sdBarKey, 47e9, 64e9),
    ]) {
      expect(find.descendant(of: card, matching: find.byKey(bar)), findsOne);
      final bar_ = tester.widget<AppSegmentBar>(find.byKey(bar));
      expect(bar_.total, total);
      expect(bar_.segments.single.value, used);
      expect(bar_.segments.single.accent, AppAccent.blue);
    }
  });

  testBothThemes('a phone without an SD card says so in the same box', (
    tester,
    dark,
  ) async {
    await _pump(
      tester,
      dark: dark,
      size: const Size(390, 1100),
      overview: const DeviceOverview(
        storage: StorageInfo(
          totalBytes: 256000000000,
          freeBytes: 114000000000,
          hasSdCard: false,
        ),
      ),
    );
    final sd = tester.widget<AppChartCard>(_sd);
    expect(sd.value, DeviceStrings.unavailable);
    expect(sd.unit, isNull);
    expect(sd.caption, _dpt.noSdCard);
    expect(sd.semanticLabel, 'Cartão SD, Sem cartão SD');
    // No card: an empty bar.
    expect(
      tester.widget<AppSegmentBar>(find.byKey(OverviewPage.sdBarKey)).segments,
      isEmpty,
    );
    expect(tester.getSize(_sd), tester.getSize(_internal));
    expect(tester.takeException(), isNull);
  });

  testBothThemes('each storage card reads as one sentence and opens storage', (
    tester,
    dark,
  ) async {
    final handle = tester.ensureSemantics();
    final opened = <HardwarePart>[];
    await _pump(
      tester,
      dark: dark,
      size: const Size(390, 1400),
      onOpen: opened.add,
    );
    expect(
      tester.getSemantics(_internal),
      isSemantics(
        label: 'Interno, 142 GB, de 256 GB · 114 GB livres',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(_sd),
      isSemantics(
        label: 'Cartão SD, 47,0 GB, de 64 GB · 17,0 GB livres',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(_internal);
    await tester.tap(_sd);
    expect(opened, [HardwarePart.storage, HardwarePart.storage]);
    handle.dispose();
  });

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

  testBothThemes('the axis follows the chosen period (frame 31)', (
    tester,
    dark,
  ) async {
    await _pump(
      tester,
      dark: dark,
      state: DashboardState(
        period: DashboardPeriod.oneHour,
        series: _frame30.series,
      ),
    );
    expect(tester.widget<AppChartCard>(_chart(_pt.cpu)).startLabel, '−1 h');
    expect(
      tester.widget<AppChartCard>(_chart(_pt.cpu)).semanticLabel,
      'CPU, 37 %, últimos 1 h',
    );
  });

  testBothThemes('a cpu estimated from the cores is titled its load', (
    tester,
    dark,
  ) async {
    await _pump(
      tester,
      dark: dark,
      overview: const DeviceOverview(
        cpu: CpuInfo(usagePercent: 37, usageSource: CpuUsageSource.frequency),
      ),
    );
    expect(_chart(_pt.cpu), findsNothing);
    final cpu = tester.widget<AppChartCard>(_chart(_pt.cpuLoadChart));
    expect(find.text('CARGA DA CPU'), findsOneWidget);
    expect(cpu.value, '37');
    expect(cpu.semanticLabel, 'Carga da CPU, 37 %, últimos 5 min');
    expect(tester.takeException(), isNull);
  });

  testBothThemes('the load title holds through a read that names no source', (
    tester,
    dark,
  ) async {
    await _pump(
      tester,
      dark: dark,
      state: DashboardState(
        series: _frame30.series,
        cpuUsageSource: CpuUsageSource.frequency,
      ),
      overview: const DeviceOverview(cpu: CpuInfo(usagePercent: 37)),
    );
    expect(_chart(_pt.cpuLoadChart), findsOneWidget);
  });

  testBothThemes('a cpu measured from the kernel keeps the CPU title', (
    tester,
    dark,
  ) async {
    await _pump(
      tester,
      dark: dark,
      overview: const DeviceOverview(
        cpu: CpuInfo(usagePercent: 37, usageSource: CpuUsageSource.stat),
      ),
    );
    expect(_chart(_pt.cpu), findsOneWidget);
    expect(_chart(_pt.cpuLoadChart), findsNothing);
  });

  testBothThemes('collecting shows "Coletando dados…" on each chart '
      '(frame 32)', (tester, dark) async {
    await _pump(
      tester,
      dark: dark,
      state: _collecting,
      size: const Size(390, 1100),
    );
    expect(find.text(_dpt.collecting), findsNWidgets(5));
    final temp = tester.widget<AppChartCard>(_chart(_pt.temperature));
    expect(temp.series.every((s) => s.legend == null), isTrue);
    expect(temp.caption, 'mín. — · máx. —');
    expect(tester.widget<AppChartCard>(_chart(_pt.cpu)).value, '37');
  });

  testBothThemes('a reading the phone never gives is a dash and an empty '
      'plot', (tester, dark) async {
    await _pump(
      tester,
      dark: dark,
      state: DashboardState(
        series: {
          ..._frame30.series,
          Reading.gpu: ReadingSeries(points: List.filled(150, null)),
        },
      ),
    );
    final gpu = tester.widget<AppChartCard>(_chart(_pt.gpu));
    expect(gpu.value, DeviceStrings.unavailable);
    expect(gpu.unit, isNull);
    expect(gpu.caption, 'mín. — · máx. —');
    expect(gpu.collectingLabel, isNull);
    expect(gpu.series.single.points.every((p) => p == null), isTrue);
    expect(gpu.semanticLabel, 'GPU, ${_pt.noReading}, últimos 5 min');
  });

  testBothThemes('a cpu and gpu this phone never gives say so (frame 30b)', (
    tester,
    dark,
  ) async {
    final none = ReadingSeries(points: List.filled(150, null));
    await _pump(
      tester,
      dark: dark,
      size: const Size(390, 1100),
      state: DashboardState(
        series: {..._frame30.series, Reading.cpu: none, Reading.gpu: none},
        unavailable: const {Reading.cpu, Reading.gpu},
      ),
    );
    expect(find.text(_dpt.unavailableHere), findsNWidgets(2));
    for (final title in [_pt.cpu, _pt.gpu]) {
      final card = tester.widget<AppChartCard>(_chart(title));
      expect(card.collectingLabel, _dpt.unavailableHere);
      expect(card.value, DeviceStrings.unavailable);
      expect(card.unit, isNull);
      expect(card.caption, 'mín. — · máx. —');
      expect(card.semanticLabel, '$title, Indisponível neste aparelho');
    }
    // Same box as the cards that draw a plot.
    expect(
      tester.getSize(_chart(_pt.gpu)),
      tester.getSize(_chart(_pt.temperature)),
    );
    expect(
      tester.widget<AppChartCard>(_chart(_pt.ramLabel)).collectingLabel,
      isNull,
    );
  });

  testBothThemes('the unavailable notice is read as one sentence', (
    tester,
    dark,
  ) async {
    final handle = tester.ensureSemantics();
    final none = ReadingSeries(points: List.filled(150, null));
    await _pump(
      tester,
      dark: dark,
      state: DashboardState(
        series: {..._frame30.series, Reading.gpu: none},
        unavailable: const {Reading.gpu},
      ),
    );
    expect(
      tester.getSemantics(_chart(_pt.gpu)),
      isSemantics(
        label: 'GPU, Indisponível neste aparelho',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testBothThemes('text scale 2.0 keeps the unavailable cards whole', (
    tester,
    dark,
  ) async {
    final none = ReadingSeries(points: List.filled(150, null));
    await _pump(
      tester,
      dark: dark,
      size: const Size(360, 640),
      textScale: 2,
      state: DashboardState(
        series: {..._frame30.series, Reading.cpu: none, Reading.gpu: none},
        unavailable: const {Reading.cpu, Reading.gpu},
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(_chart(_pt.temperature), 200);
    expect(
      tester.getSize(_chart(_pt.temperature)).height,
      tester.getSize(_chart(_pt.gpu)).height,
    );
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

  testWidgets('builds on a screen wider than the design', (tester) async {
    // A 412 wide phone scales the 40 gear circle past the fixed 44 target.
    // The scale is global: put it back for the tests that follow.
    addTearDown(
      () => ScreenUtilPlus.configure(
        data: const MediaQueryData(size: AppScreen.designSize),
        designSize: AppScreen.designSize,
      ),
    );
    await _pump(tester, size: const Size(412, 915), scaled: true);
    expect(tester.takeException(), isNull);
    expect(find.byType(AppChartCard), findsWidgets);
  });

  testWidgets('builds on a screen narrower than the design', (tester) async {
    // A 360 wide phone scales every token below its design number, while
    // the 44 touch target stays.
    addTearDown(
      () => ScreenUtilPlus.configure(
        data: const MediaQueryData(size: AppScreen.designSize),
        designSize: AppScreen.designSize,
      ),
    );
    await _pump(tester, size: const Size(360, 800), scaled: true);
    expect(tester.takeException(), isNull);
    expect(find.byType(AppChartCard), findsWidgets);
  });

  testWidgets('each card opens its part', (tester) async {
    final opened = <HardwarePart>[];
    await _pump(tester, onOpen: opened.add, size: const Size(390, 1400));
    for (final f in [
      _chart(_pt.cpu),
      _chart(_pt.gpu),
      _chart(_pt.ramLabel),
      _chart(_pt.battery),
      _chart(_pt.temperature),
      _internal,
      _sd,
      find.byKey(OverviewPage.thermalCardKey),
      find.byKey(OverviewPage.gpuCardKey),
    ]) {
      await tester.tap(f);
    }
    expect(opened, [
      HardwarePart.cpu,
      HardwarePart.gpu,
      HardwarePart.memory,
      HardwarePart.battery,
      HardwarePart.thermal,
      HardwarePart.storage,
      HardwarePart.storage,
      HardwarePart.thermal,
      HardwarePart.gpu,
    ]);
  });

  testWidgets('each card shows the icon of its part', (tester) async {
    await _pump(tester, size: const Size(390, 1400));
    for (final (f, part) in [
      (_chart(_pt.cpu), HardwarePart.cpu),
      (_chart(_pt.gpu), HardwarePart.gpu),
      (_chart(_pt.ramLabel), HardwarePart.memory),
      (_chart(_pt.battery), HardwarePart.battery),
      (_chart(_pt.temperature), HardwarePart.thermal),
      (_internal, HardwarePart.storage),
      (find.byKey(OverviewPage.thermalCardKey), HardwarePart.thermal),
      (find.byKey(OverviewPage.gpuCardKey), HardwarePart.gpu),
    ]) {
      expect(
        find.descendant(of: f, matching: find.byIcon(part.icon)),
        findsOneWidget,
        reason: part.name,
      );
    }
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

  testBothThemes('text scale 2.0 on a 360 × 640 phone: no overflow, equal '
      'heights per row', (tester, dark) async {
    await _pump(tester, dark: dark, size: const Size(360, 640), textScale: 2);
    expect(tester.takeException(), isNull);
    final rows = [
      (_chart(_pt.gpu), _chart(_pt.temperature)),
      (_chart(_pt.ramLabel), _chart(_pt.battery)),
    ];
    for (final (a, b) in rows) {
      await tester.scrollUntilVisible(b, 200);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(a).height, tester.getSize(b).height);
    }
    // The two storage cards share the last row with the thermal scale over
    // the GPU equaliser.
    await tester.scrollUntilVisible(_sd, 200);
    expect(tester.takeException(), isNull);
    final temperature = tester.getRect(find.byKey(OverviewPage.thermalCardKey));
    final internal = tester.getRect(_internal);
    final sd = tester.getRect(_sd);
    expect(internal.top, closeTo(temperature.top, .01));
    expect(
      sd.bottom,
      closeTo(tester.getRect(find.byKey(OverviewPage.gpuCardKey)).bottom, .01),
    );
    expect(internal.height, closeTo(sd.height, .01));
  });

  testWidgets('speaks spanish', (tester) async {
    await _pump(
      tester,
      locale: const Locale('es'),
      size: const Size(390, 1400),
    );
    expect(find.text('BATERÍA'), findsWidgets);
    expect(find.text('INTERNO'), findsOneWidget);
    expect(find.text('TARJETA SD'), findsOneWidget);
    expect(const DashboardStringsEs().noSdCard, 'Sin tarjeta SD');
    expect(tester.widget<AppChartCard>(_chart('RAM')).value, '5,2');
    expect(tester.widget<AppChartCard>(_chart('CPU')).endLabel, 'ahora');
    expect(const DeviceStringsEs().cpuLoadChart, 'Carga de la CPU');
  });

  testWidgets('speaks english', (tester) async {
    await _pump(
      tester,
      locale: const Locale('en', 'US'),
      size: const Size(390, 1400),
    );
    expect(find.text('BATTERY'), findsWidgets);
    expect(find.text('INTERNAL'), findsOneWidget);
    expect(find.text('SD CARD'), findsOneWidget);
    expect(const DashboardStringsEn().noSdCard, 'No SD card');
    expect(tester.widget<AppChartCard>(_chart('RAM')).value, '5.2');
    expect(tester.widget<AppChartCard>(_chart('CPU')).endLabel, 'now');
    expect(const DeviceStringsEn().cpuLoadChart, 'CPU load');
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
      expect(rings.map((r) => r.accent), [
        AppAccent.blue,
        AppAccent.violet,
        AppAccent.emerald,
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
      final pill = tester.widget<AppStatusPill>(
        find.byKey(DeviceHeroCard.statusKey),
      );
      expect(pill.label, _pt.thermalModerate);
      expect(pill.tone, AppTone.alert);
    });

    testBothThemes('the thermal card puts the CPU on the scale', (
      tester,
      dark,
    ) async {
      final opened = <HardwarePart>[];
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(390, 1400),
        onOpen: opened.add,
      );
      final card = tester.widget<AppChartCard>(
        find.byKey(OverviewPage.thermalCardKey),
      );
      expect(card.value, '41');
      expect(card.unit, '°C');
      expect(card.caption, _pt.thermalModerate);
      expect(card.compact, isTrue);
      final scale = tester.widget<AppGradientScale>(
        find.byType(AppGradientScale),
      );
      // 41 °C between 20 and 80.
      expect(scale.position, closeTo(21 / 60, .001));
      await tester.tap(find.byKey(OverviewPage.thermalCardKey));
      expect(opened, [HardwarePart.thermal]);
    });

    testBothThemes('the GPU card draws the latest readings as an equaliser', (
      tester,
      dark,
    ) async {
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(390, 1400),
      );
      final card = tester.widget<AppChartCard>(
        find.byKey(OverviewPage.gpuCardKey),
      );
      expect(card.value, '24');
      expect(card.caption, 'Mali-G715');
      final bars = tester
          .widgetList<FractionallySizedBox>(find.byKey(AppEqualizer.barKey))
          .toList();
      expect(bars, isNotEmpty);
      // The newest reading is the last bar.
      expect(bars.last.heightFactor, closeTo(.24, .001));
    });

    testBothThemes('the display tile shows the refresh rate and the size', (
      tester,
      dark,
    ) async {
      final opened = <HardwarePart>[];
      await _pump(
        tester,
        dark: dark,
        overview: rich,
        size: const Size(390, 1400),
        onOpen: opened.add,
      );
      final tile = tester.widget<AppMetricTile>(
        find.byKey(OverviewPage.displayTileKey),
      );
      expect(tile.value, '120');
      expect(tile.unit, 'Hz');
      expect(tile.caption, '1344 × 2992');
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
  });
}
