import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_area_chart_card.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_stat_card.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/gpu_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';
import '../widgets/stat_row.dart';

/// GPU: load, clock and the graphics stack.
class GpuPage extends StatelessWidget {
  const GpuPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => DetailPage<GpuInfo>(
    title: DeviceStrings.gpu,
    onBack: onBack,
    builder: (context, gpu, history) {
      final usage = gpu.usagePercent;
      final (mhz, maxMhz) = (gpu.frequencyMhz, gpu.maxFrequencyMhz);
      return [
        StatRow(
          children: [
            AppStatCard(
              label: DeviceStrings.usage,
              value: usage == null
                  ? DeviceStrings.unavailable
                  : formatDecimal(usage, digits: 0),
              unit: usage == null ? null : '%',
              caption: gpu.renderer,
              progress: usage == null ? null : usage / 100,
            ),
            AppStatCard(
              label: DeviceStrings.frequency,
              value: mhz == null
                  ? DeviceStrings.unavailable
                  : formatDecimal(mhz, digits: 0),
              unit: mhz == null ? null : 'MHz',
              caption: maxMhz == null
                  ? null
                  : DeviceStrings.maxFrequency(
                      DeviceFormat.frequencyMhz(maxMhz),
                    ),
              progress: mhz == null || maxMhz == null || maxMhz <= 0
                  ? null
                  : (mhz / maxMhz).clamp(0, 1).toDouble(),
              tone: AppTone.success,
            ),
          ],
        ),
        AppInfoRows(
          rows: [
            AppInfoRow(DeviceStrings.renderer, DeviceFormat.text(gpu.renderer)),
            AppInfoRow(DeviceStrings.vendor, DeviceFormat.text(gpu.vendor)),
            AppInfoRow(
              DeviceStrings.openGl,
              DeviceFormat.text(gpu.glEsVersion),
            ),
            AppInfoRow(
              DeviceStrings.vulkan,
              DeviceFormat.text(gpu.vulkanVersion),
            ),
            AppInfoRow(
              DeviceStrings.glExtensions,
              gpu.glExtensionCount?.toString() ?? DeviceStrings.unavailable,
            ),
          ],
        ),
        if (history.isNotEmpty)
          AppAreaChartCard(
            title: DeviceStrings.gpuUsageChart,
            valueLabel: DeviceFormat.percent(usage),
            values: history,
            minY: 0,
            maxY: 100,
          ),
      ];
    },
  );
}
