import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_area_chart_card.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../domain/entities/cpu_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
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
  Widget build(BuildContext context) => DetailPage<CpuInfo>(
    title: DeviceStrings.cpu,
    onBack: onBack,
    builder: (context, cpu, history) => [
      AppInfoRows(
        rows: [
          AppInfoRow(DeviceStrings.chipset, DeviceFormat.text(cpu.chipset)),
          AppInfoRow(DeviceStrings.architecture, switch (cpu.is64Bit) {
            true => DeviceStrings.bit64,
            false => DeviceStrings.bit32,
            null => DeviceStrings.unavailable,
          }),
          AppInfoRow(DeviceStrings.coresLabel, coreLayout(cpu)),
          AppInfoRow(DeviceStrings.governor, DeviceFormat.text(cpu.governor)),
          AppInfoRow(DeviceStrings.frequency, frequencyRange(cpu)),
          AppInfoRow(DeviceStrings.abis, DeviceFormat.list(cpu.abis)),
        ],
      ),
      AppAreaChartCard(
        title: DeviceStrings.cpuUsageChart,
        valueLabel: DeviceFormat.percent(cpu.usage),
        values: history,
        minY: 0,
        maxY: 100,
      ),
      if (cpu.cores.isNotEmpty)
        AppCard(
          padding: EdgeInsets.zero,
          child: AppListTile(
            leading: const AppIconBox(icon: Icons.show_chart),
            title: DeviceStrings.perCoreFrequency,
            subtitle: DeviceStrings.seeAllCores(cpu.cores.length),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenCores,
          ),
        ),
    ],
  );
}
