import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_stat_card.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/storage_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';
import '../widgets/stat_row.dart';

/// Internal storage: used, free and how it is set up.
class StoragePage extends StatelessWidget {
  const StoragePage({super.key, required this.onBack});

  final VoidCallback onBack;

  static Quantity? _quantity(int? bytes) =>
      bytes == null ? null : splitBytes(bytes);

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<StorageInfo>(
      title: s.storage,
      onBack: onBack,
      builder: (context, info, history) {
        final used = _quantity(info.usedBytes);
        final free = _quantity(info.freeBytes);
        final total = info.totalBytes;
        final ratio = info.usedRatio;
        return [
          StatRow(
            children: [
              AppStatCard(
                label: s.used,
                value: used?.$1 ?? DeviceStrings.unavailable,
                unit: used?.$2,
                caption: total == null
                    ? null
                    : s.ofTotal(formatMarketedBytes(total)),
                progress: ratio,
              ),
              AppStatCard(
                label: s.free,
                value: free?.$1 ?? DeviceStrings.unavailable,
                unit: free?.$2,
                caption: ratio == null
                    ? null
                    : s.percentAvailable(
                        DeviceFormat.percent((1 - ratio) * 100),
                      ),
                progress: ratio == null ? null : 1 - ratio,
                tone: AppTone.success,
              ),
            ],
          ),
          AppInfoRows(
            rows: [
              AppInfoRow(s.type, DeviceFormat.text(info.type)),
              AppInfoRow(s.fileSystem, DeviceFormat.text(info.fileSystem)),
              AppInfoRow(s.encryption, DeviceFormat.text(info.encryption)),
              AppInfoRow(s.sdCard, switch (info.hasSdCard) {
                true => s.yes,
                false => s.notAvailable,
                null => DeviceStrings.unavailable,
              }),
            ],
          ),
        ];
      },
    );
  }
}
