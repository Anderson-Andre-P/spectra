import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_chart_card.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_range_bar.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_segment_bar.dart';
import '../../domain/entities/memory_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_chart_card.dart';
import '../widgets/detail_page.dart';

/// RAM and swap: what is in use, what is cached, what is free.
class MemoryPage extends StatelessWidget {
  const MemoryPage({super.key, required this.onBack});

  final VoidCallback onBack;

  /// The RAM split into three parts that add up to the total: in use, held
  /// by the cache (it can be given back) and free. `null` when the phone
  /// reports no total or no available figure.
  static ({int used, int cached, int free})? composition(MemoryInfo mem) {
    final (total, available) = (mem.totalBytes, mem.availableBytes);
    if (total == null || available == null || total <= 0) return null;
    final used = (total - available).clamp(0, total);
    final cached = (mem.cachedBytes ?? 0).clamp(0, available);
    return (used: used, cached: cached, free: available - cached);
  }

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<MemoryInfo>(
      title: s.memory,
      onBack: onBack,
      builder: (context, mem, history) {
        final total = mem.totalBytes;
        final parts = composition(mem);
        final marketed = total == null ? null : formatMarketedBytes(total);
        final (size, unit) = switch (marketed?.split(' ')) {
          [final v, final u] => (v, u),
          _ => (DeviceStrings.unavailable, null),
        };
        final ratio = mem.usedRatio;
        final swapTotal = mem.swapTotalBytes;
        final speed = mem.speedMhz;
        return [
          AppHeroCard(
            overline: mem.type ?? s.memory,
            value: size,
            unit: unit,
            detail: [
              if (mem.availableBytes case final a?)
                '${formatBytes(a)} ${s.available.toLowerCase()}',
              if (speed != null) '$speed MHz',
            ].join(' · '),
            tone: AppHeroTone.indigo,
            trailing: ratio == null
                ? null
                : AppHeroStatBox(
                    label: s.inUse,
                    value: DeviceFormat.percent(ratio * 100),
                  ),
          ),
          if (parts != null && total != null)
            AppSectionCard(
              title: s.composition,
              trailing: marketed,
              children: [
                AppSegmentBar(
                  total: total.toDouble(),
                  segments: [
                    AppSegment(
                      value: parts.used.toDouble(),
                      accent: AppAccent.indigo,
                    ),
                    AppSegment(
                      value: parts.cached.toDouble(),
                      accent: AppAccent.violet,
                    ),
                  ],
                ),
                for (final (name, bytes, accent) in [
                  (s.inUse, parts.used, AppAccent.indigo),
                  (s.cached, parts.cached, AppAccent.violet),
                  (s.free, parts.free, AppAccent.slate),
                ])
                  AppLegendRow(
                    name: name,
                    value: formatBytes(bytes),
                    detail: DeviceFormat.percent(bytes / total * 100),
                    accent: accent,
                  ),
              ],
            ),
          if (history.isNotEmpty)
            DetailChartCard(
              title: s.usage,
              current: ratio == null ? null : ratio * 100,
              unit: '%',
              history: history,
              window: DetailChartWindow.minute,
              minY: 0,
              maxY: 100,
              accent: AppAccent.indigo,
              fill: AppChartFill.all,
            ),
          if (swapTotal != null)
            AppSectionCard(
              title: s.zramSwap,
              trailing: swapTotal <= 0 ? null : formatBytes(swapTotal),
              children: [
                AppRangeBar(value: mem.swapUsedRatio, accent: AppAccent.violet),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '${DeviceFormat.bytes(mem.swapUsedBytes)} '
                        '${s.used.toLowerCase()}',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium.copyWith(
                          color: context.colors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        '${DeviceFormat.bytes(mem.swapFreeBytes)} '
                        '${s.free.toLowerCase()}',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.chartCaption.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          AppSpecGrid(
            specs: [
              // The phone's own RAM type and speed are not in any public API:
              // a tile that would read "—" is left out.
              if (mem.type != null) (s.type, DeviceFormat.text(mem.type)),
              if (speed != null) (s.speed, '$speed MHz'),
              (s.perAppLimit, DeviceFormat.megabytes(mem.perAppLimitMb)),
              (s.jvmHeap, DeviceFormat.megabytes(mem.largeHeapMb)),
            ],
          ),
        ];
      },
    );
  }
}
