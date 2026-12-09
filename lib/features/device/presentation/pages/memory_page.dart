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
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<MemoryInfo>(
      title: s.memory,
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
                label: s.ramLabel,
                value: ram?.$1 ?? DeviceStrings.unavailable,
                unit: ram?.$2,
                caption: total == null
                    ? null
                    : s.ofTotal(formatMarketedBytes(total)),
                progress: mem.usedRatio,
                tone: AppTone.success,
              ),
              AppStatCard(
                label: s.swap,
                value: swap?.$1 ?? DeviceStrings.unavailable,
                unit: swap?.$2,
                caption: swapTotal == null || swapTotal <= 0
                    ? null
                    : s.ofTotal(formatBytes(swapTotal)),
                progress: mem.swapUsedRatio,
              ),
            ],
          ),
          AppInfoRows(
            rows: [
              AppInfoRow(
                s.totalRam,
                total == null
                    ? DeviceStrings.unavailable
                    : formatMarketedBytes(total),
              ),
              AppInfoRow(s.inUse, DeviceFormat.bytes(mem.usedBytes)),
              AppInfoRow(s.cached, DeviceFormat.bytes(mem.cachedBytes)),
              AppInfoRow(s.available, DeviceFormat.bytes(mem.availableBytes)),
              AppInfoRow(
                s.perAppLimit,
                DeviceFormat.megabytes(mem.perAppLimitMb),
              ),
              AppInfoRow(s.type, DeviceFormat.text(mem.type)),
              AppInfoRow(
                s.speed,
                mem.speedMhz == null
                    ? DeviceStrings.unavailable
                    : '${mem.speedMhz} MHz',
              ),
              AppInfoRow(s.jvmHeap, DeviceFormat.megabytes(mem.largeHeapMb)),
            ],
          ),
        ];
      },
    );
  }
}
