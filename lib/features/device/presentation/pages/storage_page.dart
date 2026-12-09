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
  Widget build(BuildContext context) => DetailPage<StorageInfo>(
    title: DeviceStrings.storage,
    onBack: onBack,
    builder: (context, s, history) {
      final used = _quantity(s.usedBytes);
      final free = _quantity(s.freeBytes);
      final total = s.totalBytes;
      final ratio = s.usedRatio;
      return [
        StatRow(
          children: [
            AppStatCard(
              label: DeviceStrings.used,
              value: used?.$1 ?? DeviceStrings.unavailable,
              unit: used?.$2,
              caption: total == null
                  ? null
                  : DeviceStrings.ofTotal(formatMarketedBytes(total)),
              progress: ratio,
            ),
            AppStatCard(
              label: DeviceStrings.free,
              value: free?.$1 ?? DeviceStrings.unavailable,
              unit: free?.$2,
              caption: ratio == null
                  ? null
                  : DeviceStrings.percentAvailable(
                      DeviceFormat.percent((1 - ratio) * 100),
                    ),
              progress: ratio == null ? null : 1 - ratio,
              tone: AppTone.success,
            ),
          ],
        ),
        AppInfoRows(
          rows: [
            AppInfoRow(DeviceStrings.type, DeviceFormat.text(s.type)),
            AppInfoRow(
              DeviceStrings.fileSystem,
              DeviceFormat.text(s.fileSystem),
            ),
            AppInfoRow(
              DeviceStrings.encryption,
              DeviceFormat.text(s.encryption),
            ),
            AppInfoRow(DeviceStrings.sdCard, switch (s.hasSdCard) {
              true => DeviceStrings.yes,
              false => DeviceStrings.notAvailable,
              null => DeviceStrings.unavailable,
            }),
          ],
        ),
      ];
    },
  );
}
