import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_chart_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_plot_card.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../application/section_bloc.dart';
import '../../domain/entities/gpu_info.dart';
import '../dashboard_strings.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_chart_card.dart';
import '../widgets/detail_page.dart';

/// GPU: load, clock and the graphics stack.
class GpuPage extends StatelessWidget {
  const GpuPage({super.key, required this.onBack});

  final VoidCallback onBack;

  /// Two readings with a value: a line to draw.
  static bool _hasPlot(List<double?> lane) =>
      lane.length > 1 && lane.any((v) => v != null);

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<GpuInfo>(
      title: s.gpu,
      onBack: onBack,
      builder: (context, gpu, history) {
        final usage = gpu.usagePercent;
        final (mhz, maxMhz) = (gpu.frequencyMhz, gpu.maxFrequencyMhz);
        final lanes = context.select((SectionBloc<GpuInfo> b) => b.state.lanes);
        final clock = lanes.isEmpty ? const <double?>[] : lanes.first;
        final (vulkan, gl) = (gpu.vulkanVersion, gpu.glEsVersion);
        final stack = [
          if (vulkan != null) AppChip(label: '${s.vulkan} $vulkan'),
          if (gl != null) AppChip(label: '${s.openGl} $gl'),
          if (gpu.renderer case final renderer?) AppChip(label: renderer),
          if (gpu.vendor case final vendor?)
            AppChip(label: '${s.vendor} $vendor'),
          if (gpu.glExtensionCount case final n?)
            AppChip(label: '${s.glExtensions} $n'),
        ];
        return [
          AppHeroCard(
            overline: DeviceFormat.gpuName(gpu.renderer) ?? s.gpu,
            value: usage == null
                ? DeviceStrings.unavailable
                : formatDecimal(usage, digits: 0),
            unit: usage == null ? null : '%',
            detail: switch ([
              if (usage == null) DashboardStrings.of(context).unavailableHere,
              if (mhz != null) DeviceFormat.frequencyMhz(mhz),
            ]) {
              [] => null,
              final parts => parts.join(' · '),
            },
            liveLabel: s.live,
            tone: AppHeroTone.sky,
          ),
          if (history.isNotEmpty)
            DetailChartCard(
              title: s.gpuUsageChart,
              current: usage,
              unit: '%',
              history: history,
              window: DetailChartWindow.minute,
              minY: 0,
              maxY: 100,
              accent: AppAccent.sky,
              fill: AppChartFill.all,
            ),
          if (_hasPlot(clock))
            AppPlotCard(
              title: DetailChartWindow.minute.titled(s.gpuClock),
              trailing: mhz == null
                  ? null
                  : Text(
                      DeviceFormat.frequencyMhz(mhz),
                      maxLines: 1,
                      style: AppTypography.rowTitle.copyWith(
                        color: context.colors.textPrimary,
                      ),
                    ),
              minY: 0,
              maxY: maxMhz,
              fill: true,
              semanticLabel: s.gpuClock,
              series: [
                AppChartSeries(
                  points: clock,
                  accent: AppAccent.indigo,
                  stepped: true,
                ),
              ],
              footer: maxMhz == null
                  ? null
                  : Text(
                      s.maxFrequency(DeviceFormat.frequencyMhz(maxMhz)),
                      maxLines: 1,
                      style: AppTypography.chartCaption.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
            ),
          if (stack.isNotEmpty)
            AppSectionCard(
              title: s.graphicsStack,
              children: [AppChipWrap(chips: stack)],
            ),
        ];
      },
    );
  }
}
