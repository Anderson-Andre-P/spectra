import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_chart_card.dart';
import 'package:spectra/core/widgets/app_range_bar.dart';
import 'package:spectra/core/widgets/app_segment_bar.dart';
import 'package:spectra/features/device/domain/entities/memory_info.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/memory_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

const _pt = DeviceStringsPt();

const _mem = MemoryInfo(
  totalBytes: 11200000000,
  availableBytes: 6000000000,
  cachedBytes: 2900000000,
  swapTotalBytes: 4000000000,
  swapFreeBytes: 3200000000,
  perAppLimitMb: 512,
  type: 'LPDDR5X',
  speedMhz: 4266,
);

void main() {
  test('the composition adds up to the total and clamps the cache', () {
    final parts = MemoryPage.composition(_mem)!;
    expect(parts.used, 5200000000);
    expect(parts.cached, 2900000000);
    expect(parts.free, 3100000000);
    expect(parts.used + parts.cached + parts.free, _mem.totalBytes);
    final over = MemoryPage.composition(
      const MemoryInfo(totalBytes: 100, availableBytes: 40, cachedBytes: 90),
    )!;
    expect((over.used, over.cached, over.free), (60, 40, 0));
    expect(MemoryPage.composition(const MemoryInfo(totalBytes: 100)), isNull);
  });

  testBothThemes('memory shows use against the size it is sold as', (
    tester,
    dark,
  ) async {
    await pumpSection<MemoryInfo>(
      tester,
      _mem,
      MemoryPage(onBack: () {}),
      dark: dark,
      sample: (m) => (m.usedRatio ?? 0) * 100,
    );
    // The hero: type, the size it is sold as, what is available.
    expect(find.text('LPDDR5X'), findsWidgets);
    expect(find.text('12', findRichText: true), findsOneWidget);
    expect(find.textContaining('4266 MHz'), findsWidgets);
    expect(find.text('46%'), findsNWidgets(2));
    // The composition: one legend row each, in bytes and in share.
    expect(find.byType(AppSegmentBar), findsOneWidget);
    expect(find.text('5,2 GB'), findsOneWidget);
    expect(find.text('2,9 GB'), findsOneWidget);
    expect(find.text('3,1 GB'), findsOneWidget);
    // The swap: used and free.
    expect(find.text('800 MB usado'), findsOneWidget);
    expect(find.text('4,0 GB'), findsOneWidget);
    expect(
      tester.widget<AppRangeBar>(find.byType(AppRangeBar)).value,
      closeTo(.2, .001),
    );
    expect(find.text('512 MB'), findsOneWidget);
    final chart = tester.widget<AppChartCard>(find.byType(AppChartCard));
    expect(chart.series.single.accent, AppAccent.indigo);
    expect(chart.unit, '%');
  });

  testBothThemes('memory with no swap shows no swap total', (
    tester,
    dark,
  ) async {
    await pumpSection<MemoryInfo>(
      tester,
      const MemoryInfo(
        totalBytes: 4000000000,
        availableBytes: 1000000000,
        swapTotalBytes: 0,
        swapFreeBytes: 0,
      ),
      MemoryPage(onBack: () {}),
      dark: dark,
    );
    expect(find.text(_pt.zramSwap.toUpperCase()), findsOneWidget);
    expect(find.textContaining('de 0'), findsNothing);
    expect(find.byType(AppChartCard), findsNothing);
  });

  testBothThemes('memory without readings shows dashes, not a crash', (
    tester,
    dark,
  ) async {
    await pumpSection<MemoryInfo>(
      tester,
      const MemoryInfo(),
      MemoryPage(onBack: () {}),
      dark: dark,
    );
    expect(find.byType(AppSegmentBar), findsNothing);
    expect(find.text('—'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
