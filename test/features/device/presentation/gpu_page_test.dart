import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/theme/app_colors.dart';
import 'package:spectra/core/widgets/app_plot_card.dart';
import 'package:spectra/core/widgets/app_chip.dart';
import 'package:spectra/core/widgets/app_hero_card.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/domain/entities/gpu_info.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/pages/gpu_page.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_section.dart';

const _gpu = GpuInfo(
  renderer: 'Mali-G715',
  vendor: 'ARM',
  glEsVersion: '3.2',
  glExtensionCount: 212,
  vulkanVersionInt: (1 << 22) | (3 << 12),
  usagePercent: 24,
  frequencyMhz: 848,
  maxFrequencyMhz: 890,
);

void main() {
  testBothThemes('GPU shows the hero, the load chart and the stack', (
    tester,
    dark,
  ) async {
    await pumpSection<GpuInfo>(
      tester,
      _gpu,
      GpuPage(onBack: () {}),
      dark: dark,
      sample: (g) => g.usagePercent,
    );
    expect(find.text('MALI-G715'), findsOneWidget);
    expect(find.byKey(AppHeroCard.liveKey), findsOneWidget);
    expect(find.text('24', findRichText: true), findsOneWidget);
    expect(find.text('848 MHz'), findsOneWidget);
    final chart = tester.widget<AppPlotCard>(find.byType(AppPlotCard));
    expect(chart.title, 'Uso da GPU · 60 s');
    expect(chart.series.single.accent, AppAccent.sky);
    expect(chart.fill, isTrue);
    expect(find.text('mín. 24 % · máx. 24 % · últimos 60 s'), findsOneWidget);
    // The graphics stack, one chip each.
    final chips = tester
        .widgetList<AppChip>(find.byType(AppChip))
        .map((c) => c.label);
    expect(chips, [
      'Vulkan 1.3.0',
      'OpenGL ES 3.2',
      'Mali-G715',
      'Fabricante ARM',
      'Extensões GL 212',
    ]);
  });

  testBothThemes('GPU plots the clock as steps once it has two readings', (
    tester,
    dark,
  ) async {
    await pumpSection<GpuInfo>(
      tester,
      _gpu,
      GpuPage(onBack: () {}),
      dark: dark,
      sample: (g) => g.usagePercent,
      lanes: [(g) => g.frequencyMhz],
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is AppPlotCard &&
            w.title == '${const DeviceStringsPt().gpuClock} · 60 s',
      ),
      findsNothing,
    );
    tester
        .element(find.byType(GpuPage))
        .read<SectionBloc<GpuInfo>>()
        .add(const SectionTicked());
    await tester.pump();
    await tester.pump();
    final clock = tester
        .widgetList<AppPlotCard>(find.byType(AppPlotCard))
        .firstWhere(
          (c) => c.title == '${const DeviceStringsPt().gpuClock} · 60 s',
        );
    expect(clock.series.single.stepped, isTrue);
    expect(clock.series.single.accent, AppAccent.indigo);
    expect(clock.fill, isTrue);
    // The current clock at the end of the title row, the top one below.
    expect(
      find.descendant(of: find.byWidget(clock), matching: find.text('848 MHz')),
      findsOneWidget,
    );
    expect(find.text('máx. 890 MHz'), findsOneWidget);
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
    expect(find.byType(AppPlotCard), findsNothing);
    expect(find.text('ADRENO'), findsOneWidget);
  });
}
