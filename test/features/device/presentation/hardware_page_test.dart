import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_bar_meter.dart';
import 'package:spectra/core/widgets/app_chip.dart';
import 'package:spectra/core/widgets/app_gradient_scale.dart';
import 'package:spectra/core/widgets/app_metric_tile.dart';
import 'package:spectra/core/widgets/app_range_bar.dart';
import 'package:spectra/core/widgets/app_segment_bar.dart';
import 'package:spectra/core/widgets/app_sparkline.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/domain/entities/battery_info.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spectra/features/device/domain/entities/camera_info.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/device_overview.dart';
import 'package:spectra/features/device/domain/entities/display_info.dart';
import 'package:spectra/features/device/domain/entities/gpu_info.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/domain/entities/storage_info.dart';
import 'package:spectra/features/device/domain/entities/thermal_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/hardware_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

const _pt = DeviceStringsPt();

const _full = DeviceOverview(
  cpu: CpuInfo(
    chipset: 'Tensor G3',
    coreCount: 2,
    usagePercent: 38,
    cores: [
      CpuCore(index: 0, maxKhz: 2000, curKhz: 1000),
      CpuCore(index: 1, maxKhz: 2000, curKhz: 2000),
    ],
  ),
  gpu: GpuInfo(renderer: 'Mali-G715', usagePercent: 24),
  memory: MemoryInfo(totalBytes: 11200000000, availableBytes: 6000000000),
  storage: StorageInfo(totalBytes: 256000000000, freeBytes: 114000000000),
  battery: BatteryInfo(levelPercent: 82),
  display: DisplayInfo(refreshRateHz: 120, brightnessPercent: 50),
  camera: CameraInfo(
    cameras: [
      CameraLens(id: '0', facing: 'back', megapixels: 50),
      CameraLens(id: '1', facing: 'back', megapixels: 12),
      CameraLens(id: '2', facing: 'front', megapixels: 10),
    ],
  ),
  thermal: ThermalInfo(zones: [ThermalZone(name: 'cpu', temperatureC: 50)]),
);

const _clustered = DeviceOverview(
  cpu: CpuInfo(
    chipset: 'Tensor G3',
    coreCount: 4,
    cores: [
      CpuCore(index: 0, maxKhz: 1700000, curKhz: 850000),
      CpuCore(index: 1, maxKhz: 2370000, curKhz: 2370000),
      CpuCore(index: 2, maxKhz: 2370000, online: false),
      CpuCore(index: 3, maxKhz: 2910000, curKhz: 291000),
    ],
  ),
);

AppMetricTile _tile(WidgetTester tester, HardwarePart part) =>
    tester.widget(find.byKey(ValueKey(part)));

void main() {
  testBothThemes('lists every part and opens the one tapped', (
    tester,
    dark,
  ) async {
    HardwarePart? opened;
    await pumpSection<DeviceOverview>(
      tester,
      const DeviceOverview(cpu: CpuInfo(chipset: 'Tensor G3', coreCount: 9)),
      HardwarePage(onOpen: (p) => opened = p),
      dark: dark,
    );
    expect(find.text(_pt.hardwareTitle), findsOneWidget);
    expect(find.text('Tensor G3 · 9 núcleos'), findsOneWidget);
    for (final part in HardwarePart.values) {
      await tester.scrollUntilVisible(find.byKey(ValueKey(part)), 100);
      expect(
        find.text(part.title(_pt).toUpperCase()),
        findsOneWidget,
        reason: part.name,
      );
    }

    await tester.tap(find.text(_pt.thermal.toUpperCase()));
    expect(opened, HardwarePart.thermal);
  });

  testBothThemes('each part is a tile in its own colour', (tester, dark) async {
    await pumpSection<DeviceOverview>(
      tester,
      const DeviceOverview(),
      HardwarePage(onOpen: (_) {}),
      dark: dark,
    );
    for (final part in HardwarePart.values) {
      await tester.scrollUntilVisible(find.byKey(ValueKey(part)), 100);
      expect(_tile(tester, part).accent, part.accent, reason: part.name);
    }
    expect(
      HardwarePart.values.map((p) => p.accent).toSet(),
      hasLength(HardwarePart.values.length),
    );
  });

  testBothThemes('a phone with nothing to report shows dashes', (
    tester,
    dark,
  ) async {
    await pumpSection<DeviceOverview>(
      tester,
      const DeviceOverview(),
      HardwarePage(onOpen: (_) {}),
      dark: dark,
    );
    expect(_tile(tester, HardwarePart.cpu).value, '—');
    expect(_tile(tester, HardwarePart.cpu).unit, isNull);
    expect(tester.takeException(), isNull);
  });

  testBothThemes('each tile reads its part and draws a mini chart of it', (
    tester,
    dark,
  ) async {
    await pumpSection<DeviceOverview>(
      tester,
      _full,
      HardwarePage(onOpen: (_) {}),
      dark: dark,
      sample: (o) => o.gpu?.usagePercent,
    );
    // Tick once more so the GPU has two points to plot.
    tester
        .element(find.byType(HardwarePage))
        .read<SectionBloc<DeviceOverview>>()
        .add(const SectionTicked());
    await tester.pump();
    await tester.pump();
    for (final part in HardwarePart.values) {
      await tester.scrollUntilVisible(find.byKey(ValueKey(part)), 100);
    }
    Finder inside(HardwarePart p, Type t) =>
        find.descendant(of: find.byKey(ValueKey(p)), matching: find.byType(t));
    expect(_tile(tester, HardwarePart.cpu).value, '38');
    expect(inside(HardwarePart.cpu, AppBarMeter), findsOneWidget);
    expect(_tile(tester, HardwarePart.gpu).value, '24');
    expect(inside(HardwarePart.gpu, AppSparkline), findsOneWidget);
    expect(_tile(tester, HardwarePart.memory).value, '5,2');
    expect(_tile(tester, HardwarePart.memory).unit, 'GB');
    expect(
      tester
          .widget<AppRangeBar>(inside(HardwarePart.memory, AppRangeBar))
          .value,
      closeTo(.464, .001),
    );
    expect(_tile(tester, HardwarePart.storage).value, '142');
    expect(inside(HardwarePart.storage, AppSegmentBar), findsOneWidget);
    expect(_tile(tester, HardwarePart.battery).value, '82');
    expect(_tile(tester, HardwarePart.display).value, '120');
    expect(_tile(tester, HardwarePart.display).unit, 'Hz');
    expect(_tile(tester, HardwarePart.camera).value, '50');
    expect(inside(HardwarePart.camera, AppChip), findsNWidgets(2));
    expect(_tile(tester, HardwarePart.thermal).value, '50');
    final scale = tester.widget<AppGradientScale>(
      inside(HardwarePart.thermal, AppGradientScale),
    );
    expect(scale.position, .5);
    expect(HardwarePart.thermal.accent, AppAccent.orange);
  });

  testBothThemes('the CPU is a wide tile of slim bars, one per core, in the '
      'colour of its cluster', (tester, dark) async {
    await pumpSection<DeviceOverview>(
      tester,
      _clustered,
      HardwarePage(onOpen: (_) {}),
      dark: dark,
    );
    final tile = _tile(tester, HardwarePart.cpu);
    expect(tile.style, AppMetricTileStyle.wide);
    expect(tile.headline, 'Tensor G3 · 4 núcleos · 2,91 GHz');
    expect(tile.caption, isNull);
    final meter = tester.widget<AppBarMeter>(
      find.descendant(
        of: find.byKey(const ValueKey(HardwarePart.cpu)),
        matching: find.byType(AppBarMeter),
      ),
    );
    // Fastest cluster first: prime (violet), performance (blue, one of
    // them offline: empty), efficiency (green).
    expect(meter.values, [.1, 1, 0, .5]);
    expect(meter.accents, [
      AppAccent.violet,
      AppAccent.blue,
      AppAccent.blue,
      AppAccent.green,
    ]);
    expect(meter.barWidth, lessThan(20));
    // Every other tile is the hardware list's own.
    expect(_tile(tester, HardwarePart.gpu).style, AppMetricTileStyle.list);
  });

  group('the sensors tile and the search', () {
    const sensors = SizedBox(key: ValueKey('sensors'), height: 40);

    Future<void> pump(WidgetTester tester, bool dark, {Widget? tile}) =>
        pumpSection<DeviceOverview>(
          tester,
          _full,
          HardwarePage(onOpen: (_) {}, sensorsTile: tile),
          dark: dark,
        );

    testBothThemes('the sensors tile pairs with the camera', (
      tester,
      dark,
    ) async {
      await pump(tester, dark, tile: sensors);
      final camera = find.byKey(const ValueKey(HardwarePart.camera));
      await tester.scrollUntilVisible(camera, 100);
      final a = tester.getRect(camera);
      final b = tester.getRect(find.byKey(const ValueKey('sensors')));
      expect(b.left, greaterThan(a.right));
      expect(b.top, closeTo(a.top, .01));
    });

    testBothThemes('the search button opens a field that filters the tiles '
        'by name and closes with a second tap', (tester, dark) async {
      await pump(tester, dark, tile: sensors);
      expect(find.byKey(HardwarePage.searchFieldKey), findsNothing);
      await tester.tap(find.byKey(HardwarePage.searchKey));
      await tester.pump();
      expect(find.byKey(HardwarePage.searchFieldKey), findsOneWidget);
      await tester.enterText(find.byKey(HardwarePage.searchFieldKey), 'mem');
      await tester.pump();
      expect(find.byKey(const ValueKey(HardwarePart.memory)), findsOneWidget);
      expect(find.byKey(const ValueKey(HardwarePart.gpu)), findsNothing);
      expect(find.byKey(const ValueKey(HardwarePart.cpu)), findsNothing);
      expect(find.byKey(const ValueKey('sensors')), findsNothing);
      // The sensors tile is found by its own name.
      await tester.enterText(
        find.byKey(HardwarePage.searchFieldKey),
        _pt.sensors,
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('sensors')), findsOneWidget);
      await tester.tap(find.byKey(HardwarePage.searchKey));
      await tester.pump();
      expect(find.byKey(HardwarePage.searchFieldKey), findsNothing);
      expect(find.byKey(const ValueKey(HardwarePart.cpu)), findsOneWidget);
    });

    testBothThemes('a search with no match says so', (tester, dark) async {
      await pump(tester, dark);
      await tester.tap(find.byKey(HardwarePage.searchKey));
      await tester.pump();
      await tester.enterText(find.byKey(HardwarePage.searchFieldKey), 'zzz');
      await tester.pump();
      expect(find.text(_pt.noMatches), findsOneWidget);
    });

    testBothThemes('text scale 1.3 does not overflow', (tester, dark) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester, dark, tile: sensors);
      for (final part in HardwarePart.values) {
        await tester.scrollUntilVisible(find.byKey(ValueKey(part)), 100);
      }
      expect(tester.takeException(), isNull);
    });
  });
}
