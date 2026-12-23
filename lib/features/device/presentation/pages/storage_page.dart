import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_donut_chart.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_segment_bar.dart';
import '../../domain/entities/storage_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';

/// Internal storage: used against free, the SD card and how it is set up.
class StoragePage extends StatelessWidget {
  const StoragePage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<StorageInfo>(
      title: s.storage,
      onBack: onBack,
      builder: (context, info, history) {
        final (total, used, free) = (
          info.totalBytes,
          info.usedBytes,
          info.freeBytes,
        );
        final ratio = info.usedRatio;
        final marketed = total == null ? null : formatMarketedBytes(total);
        final usedParts = used == null ? null : splitBytes(used);
        final (sdTotal, sdUsed, sdFree) = (
          info.sdTotalBytes,
          info.sdUsedBytes,
          info.sdFreeBytes,
        );
        return [
          AppSectionCard(
            title: s.storage,
            trailing: marketed,
            gap: AppSpacing.mdPlus,
            children: [
              Center(
                child: AppDonutChart(
                  size: AppSizes.donutLarge,
                  strokeWidth: AppSizes.donutLargeStroke,
                  total: total?.toDouble(),
                  segments: [
                    if (used != null)
                      AppSegment(
                        value: used.toDouble(),
                        accent: AppAccent.blue,
                      ),
                  ],
                  semanticLabel: ratio == null
                      ? null
                      : '${s.used} ${DeviceFormat.percent(ratio * 100)}',
                  center: _DonutCenter(
                    value: usedParts?.$1 ?? DeviceStrings.unavailable,
                    caption: usedParts == null
                        ? s.used
                        : s.usedUnit(usedParts.$2),
                  ),
                ),
              ),
              AppLegendRow(
                name: s.used,
                value: DeviceFormat.bytes(used),
                detail: ratio == null
                    ? null
                    : DeviceFormat.percent(ratio * 100),
                accent: AppAccent.blue,
              ),
              AppLegendRow(
                name: s.free,
                value: DeviceFormat.bytes(free),
                detail: ratio == null
                    ? null
                    : DeviceFormat.percent((1 - ratio) * 100),
                accent: AppAccent.gray,
              ),
            ],
          ),
          if (sdTotal != null && sdUsed != null && sdFree != null)
            AppSectionCard(
              title: s.sdCard,
              trailing: formatMarketedBytes(sdTotal),
              children: [
                AppSegmentBar(
                  total: sdTotal.toDouble(),
                  segments: [
                    AppSegment(value: sdUsed.toDouble(), accent: AppAccent.sky),
                  ],
                ),
                AppLegendRow(
                  name: s.used,
                  value: formatBytes(sdUsed),
                  detail: DeviceFormat.percent(info.sdUsedRatio! * 100),
                  accent: AppAccent.sky,
                ),
                AppLegendRow(
                  name: s.free,
                  value: formatBytes(sdFree),
                  accent: AppAccent.slate,
                ),
              ],
            ),
          AppSpecGrid(
            specs: [
              // A tile the phone cannot fill would only read "—".
              if (info.type != null) (s.type, DeviceFormat.text(info.type)),
              if (info.fileSystem != null)
                (s.fileSystem, DeviceFormat.text(info.fileSystem)),
              if (info.encryption != null)
                (s.encryption, DeviceFormat.text(info.encryption)),
              (
                s.sdCard,
                switch (info.hasSdCard) {
                  true => s.yes,
                  false => s.notAvailable,
                  null => DeviceStrings.unavailable,
                },
              ),
            ],
          ),
        ];
      },
    );
  }
}

/// The figure in the middle of the storage donut: the amount used over
/// its unit ("GB used").
class _DonutCenter extends StatelessWidget {
  const _DonutCenter({required this.value, required this.caption});

  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          style: AppTypography.donutValue.copyWith(color: c.textPrimary),
        ),
        Text(
          caption,
          maxLines: 1,
          style: AppTypography.chartCaption.copyWith(color: c.textMuted),
        ),
      ],
    );
  }
}
