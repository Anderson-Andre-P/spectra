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
            title: s.internal,
            trailing: marketed,
            children: [
              Center(
                child: AppDonutChart(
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
                    unit: usedParts?.$2,
                    caption: s.used,
                  ),
                ),
              ),
              AppLegendRow(
                name: s.used,
                value: DeviceFormat.bytes(used),
                detail: marketed == null ? null : s.ofTotal(marketed),
                accent: AppAccent.blue,
              ),
              AppLegendRow(
                name: s.free,
                value: DeviceFormat.bytes(free),
                detail: ratio == null
                    ? null
                    : s.percentAvailable(
                        DeviceFormat.percent((1 - ratio) * 100),
                      ),
                accent: AppAccent.slate,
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
              (s.type, DeviceFormat.text(info.type)),
              (s.fileSystem, DeviceFormat.text(info.fileSystem)),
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

/// The figure in the middle of the storage donut.
class _DonutCenter extends StatelessWidget {
  const _DonutCenter({required this.value, this.unit, required this.caption});

  final String value;
  final String? unit;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final unit = this.unit;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            unit == null ? value : '$value $unit',
            style: AppTypography.tileValue.copyWith(color: c.textPrimary),
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          caption,
          style: AppTypography.chartCaption.copyWith(color: c.textMuted),
        ),
      ],
    );
  }
}
