import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/gpu_info.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/presentation/pages/cpu_cores_page.dart';
import 'package:spectra/features/device/presentation/pages/cpu_page.dart';
import 'package:spectra/features/device/presentation/pages/gpu_page.dart';
import 'package:spectra/features/device/presentation/pages/memory_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

const _cpu = CpuInfo(
  chipset: 'Tensor G3',
  coreCount: 9,
  usagePercent: 38,
  governor: 'schedutil',
  cores: [
    CpuCore(index: 0, minKhz: 400000, maxKhz: 2910000, curKhz: 2910000),
    CpuCore(index: 1, minKhz: 400000, maxKhz: 2370000, curKhz: 1185000),
    CpuCore(index: 2, minKhz: 400000, maxKhz: 2370000, curKhz: 2370000),
    CpuCore(index: 3, minKhz: 300000, maxKhz: 1700000, curKhz: 1100000),
  ],
);

void main() {
  // A phone set to a large font: nothing may overflow its card.
  Future<void> large(WidgetTester tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> scrollThrough(WidgetTester tester) async {
    final list = find.byType(SingleChildScrollView);
    for (var i = 0; i < 6; i++) {
      await tester.drag(list, const Offset(0, -400));
      await tester.pump();
    }
    expect(tester.takeException(), isNull);
  }

  testBothThemes('the CPU page holds at text scale 1.3', (tester, dark) async {
    await large(tester);
    await pumpSection<CpuInfo>(
      tester,
      _cpu,
      CpuPage(onBack: () {}, onOpenCores: () {}),
      dark: dark,
      lanes: [(c) => c.groupLoadPercent(0), (c) => c.groupLoadPercent(1)],
    );
    await scrollThrough(tester);
  });

  testBothThemes('the cores page holds at text scale 1.3', (
    tester,
    dark,
  ) async {
    await large(tester);
    await pumpSection<CpuInfo>(
      tester,
      _cpu,
      CpuCoresPage(onBack: () {}),
      dark: dark,
    );
    await scrollThrough(tester);
  });

  testBothThemes('the GPU page holds at text scale 1.3', (tester, dark) async {
    await large(tester);
    await pumpSection<GpuInfo>(
      tester,
      const GpuInfo(
        renderer: 'Mali-G715',
        vendor: 'ARM',
        usagePercent: 24,
        frequencyMhz: 848,
        maxFrequencyMhz: 890,
      ),
      GpuPage(onBack: () {}),
      dark: dark,
      sample: (g) => g.usagePercent,
    );
    await scrollThrough(tester);
  });

  testBothThemes('the memory page holds at text scale 1.3', (
    tester,
    dark,
  ) async {
    await large(tester);
    await pumpSection<MemoryInfo>(
      tester,
      const MemoryInfo(
        totalBytes: 11200000000,
        availableBytes: 6000000000,
        cachedBytes: 2900000000,
        swapTotalBytes: 4000000000,
        swapFreeBytes: 3200000000,
        type: 'LPDDR5X',
      ),
      MemoryPage(onBack: () {}),
      dark: dark,
      sample: (m) => (m.usedRatio ?? 0) * 100,
    );
    await scrollThrough(tester);
  });
}
