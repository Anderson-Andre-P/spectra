import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_stat_card.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/memory_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';
import '../widgets/stat_row.dart';

/// RAM and swap, in use and total.
class MemoryPage extends StatelessWidget {
  const MemoryPage({super.key, required this.onBack});

  final VoidCallback onBack;

  static Quantity? _quantity(int? bytes) =>
      bytes == null ? null : splitBytes(bytes);

  @override
  Widget build(BuildContext context) => DetailPage<MemoryInfo>(
    title: DeviceStrings.memory,
    onBack: onBack,
    builder: (context, mem, history) {
      final ram = _quantity(mem.usedBytes);
      final swap = _quantity(mem.swapUsedBytes);
      final total = mem.totalBytes;
      final swapTotal = mem.swapTotalBytes;
      return [
        StatRow(
          children: [
            AppStatCard(
              label: DeviceStrings.ramLabel,
              value: ram?.$1 ?? DeviceStrings.unavailable,
              unit: ram?.$2,
              caption: total == null
                  ? null
                  : DeviceStrings.ofTotal(formatMarketedBytes(total)),
              progress: mem.usedRatio,
              tone: AppTone.success,
            ),
            AppStatCard(
              label: DeviceStrings.swap,
              value: swap?.$1 ?? DeviceStrings.unavailable,
              unit: swap?.$2,
              caption: swapTotal == null || swapTotal <= 0
                  ? null
                  : DeviceStrings.ofTotal(formatBytes(swapTotal)),
              progress: mem.swapUsedRatio,
            ),
          ],
        ),
        AppInfoRows(
          rows: [
            AppInfoRow(
              DeviceStrings.totalRam,
              total == null
                  ? DeviceStrings.unavailable
                  : formatMarketedBytes(total),
            ),
            AppInfoRow(DeviceStrings.inUse, DeviceFormat.bytes(mem.usedBytes)),
            AppInfoRow(
              DeviceStrings.cached,
              DeviceFormat.bytes(mem.cachedBytes),
            ),
            AppInfoRow(
              DeviceStrings.available,
              DeviceFormat.bytes(mem.availableBytes),
            ),
            AppInfoRow(
              DeviceStrings.perAppLimit,
              DeviceFormat.megabytes(mem.perAppLimitMb),
            ),
            AppInfoRow(DeviceStrings.type, DeviceFormat.text(mem.type)),
            AppInfoRow(
              DeviceStrings.speed,
              mem.speedMhz == null
                  ? DeviceStrings.unavailable
                  : '${mem.speedMhz} MHz',
            ),
            AppInfoRow(
              DeviceStrings.jvmHeap,
              DeviceFormat.megabytes(mem.largeHeapMb),
            ),
          ],
        ),
      ];
    },
  );
}
