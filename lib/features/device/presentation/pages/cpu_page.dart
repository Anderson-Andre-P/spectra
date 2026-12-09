import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../domain/entities/cpu_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_chart_card.dart';
import '../widgets/detail_page.dart';

/// CPU: the chipset, its clocks and the load of the last minute.
class CpuPage extends StatelessWidget {
  const CpuPage({super.key, required this.onBack, required this.onOpenCores});

  final VoidCallback onBack;
  final VoidCallback onOpenCores;

  /// `9 (1 + 4 + 4)`: cores grouped by their top speed, fastest first.
  static String coreLayout(CpuInfo cpu) {
    final total = cpu.coreCount ?? cpu.cores.length;
    if (total == 0) return DeviceStrings.unavailable;
    final byMax = <int, int>{};
    for (final c in cpu.cores) {
      byMax.update(c.maxKhz ?? 0, (n) => n + 1, ifAbsent: () => 1);
    }
    if (byMax.length < 2) return '$total';
    final groups = (byMax.keys.toList()..sort((a, b) => b.compareTo(a))).map(
      (k) => byMax[k],
    );
    return '$total (${groups.join(' + ')})';
  }

  static String frequencyRange(CpuInfo cpu) {
    final (lo, hi) = (cpu.minFrequencyKhz, cpu.maxFrequencyKhz);
    if (lo == null || hi == null) return DeviceFormat.frequencyKhz(hi);
    return '${formatFrequencyKhz(lo)} – ${formatFrequencyKhz(hi)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<CpuInfo>(
      title: s.cpu,
      onBack: onBack,
      builder: (context, cpu, history) => [
        AppInfoRows(
          rows: [
            AppInfoRow(s.chipset, DeviceFormat.text(cpu.chipset)),
            AppInfoRow(s.architecture, switch (cpu.is64Bit) {
              true => s.bit64,
              false => s.bit32,
              null => DeviceStrings.unavailable,
            }),
            AppInfoRow(s.coresLabel, coreLayout(cpu)),
            AppInfoRow(s.governor, DeviceFormat.text(cpu.governor)),
            AppInfoRow(s.frequency, frequencyRange(cpu)),
            AppInfoRow(s.abis, DeviceFormat.list(cpu.abis)),
          ],
        ),
        DetailChartCard(
          // Android 8+ gives only an estimate from the cores' speed.
          title: cpu.usageSource == CpuUsageSource.frequency
              ? s.cpuLoadChart
              : s.cpuUsageChart,
          icon: Icons.memory,
          current: cpu.usage,
          unit: '%',
          history: history,
          window: DetailChartWindow.minute,
          minY: 0,
          maxY: 100,
        ),
        if (cpu.cores.isNotEmpty)
          AppCard(
            padding: EdgeInsets.zero,
            child: AppListTile(
              leading: const AppIconBox(icon: Icons.show_chart),
              title: s.perCoreFrequency,
              subtitle: s.seeAllCores(cpu.cores.length),
              trailing: const Icon(Icons.chevron_right),
              onTap: onOpenCores,
            ),
          ),
      ],
    );
  }
}
