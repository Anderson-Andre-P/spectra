import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_range_bar.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../domain/entities/cpu_info.dart';
import '../cpu_clusters.dart';
import '../cpu_cores_naming.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';

/// Every core with its current clock against its top speed, grouped by
/// cluster.
class CpuCoresPage extends StatelessWidget {
  const CpuCoresPage({super.key, required this.onBack});

  final VoidCallback onBack;

  /// `400–2,910 MHz`: the lowest floor to the highest ceiling.
  static String scalingRange(CpuInfo cpu) {
    final (lo, hi) = (cpu.minFrequencyKhz, cpu.maxFrequencyKhz);
    if (lo == null || hi == null) return DeviceStrings.unavailable;
    return '${formatDecimal(lo / 1000, digits: 0)}–'
        '${formatDecimal(hi / 1000, digits: 0)} MHz';
  }

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<CpuInfo>(
      title: s.cpuCores,
      onBack: onBack,
      builder: (context, cpu, history) {
        final clusters = CpuCluster.group(cpu);
        final loads = [
          for (final c in cpu.cores)
            if (c.online != false) ?c.load,
        ];
        final average = loads.isEmpty
            ? null
            : loads.reduce((a, b) => a + b) / loads.length * 100;
        final online = cpu.cores.where((c) => c.online != false).length;
        return [
          AppHeroCard(
            overline: s.cores(cpu.cores.length),
            value: '${clusters.length}',
            unit: clusters.isEmpty ? null : s.clusterUnit(clusters.length),
            detail: clusters.length < 2
                ? null
                : clusters.map((c) => c.cores.length).join(' + '),
            liveLabel: s.live,
            trailing: average == null
                ? null
                : AppHeroStatBox(
                    label: s.average,
                    value: '${formatDecimal(average, digits: 0)}%',
                  ),
          ),
          for (final cluster in clusters) _ClusterCard(cluster: cluster),
          AppSpecGrid(
            specs: [
              (s.governor, DeviceFormat.text(cpu.governor)),
              if (cpu.cores.isNotEmpty)
                (s.onlineCores, s.onlineOf(online, cpu.cores.length)),
              if (cpu.minFrequencyKhz != null && cpu.maxFrequencyKhz != null)
                (s.scaling, scalingRange(cpu)),
            ],
          ),
        ];
      },
    );
  }
}

/// A cluster: its name and top clock, then a row for each of its cores.
class _ClusterCard extends StatelessWidget {
  const _ClusterCard({required this.cluster});

  final CpuCluster cluster;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    final max = cluster.maxKhz;
    final accent = cluster.kind.accent;
    // The part the cluster's cores are made of, when they all agree.
    final models = {for (final core in cluster.cores) ?armCoreName(core.part)};
    return AppCard(
      radius: AppRadius.brX2l,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accent(accent),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: AppSizes.clusterDot),
              ),
              SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  cluster.kind.label(s),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.section.copyWith(color: c.textPrimary),
                ),
              ),
              if (models.length == 1) ...[
                SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    models.single,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.chartCaption.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (max != null)
                AppChip(
                  label: s.maxFrequency(DeviceFormat.frequencyKhz(max)),
                  accent: accent,
                ),
            ],
          ),
          for (final core in cluster.cores) ...[
            SizedBox(height: AppSpacing.md),
            _CoreRow(core: core, cluster: cluster),
          ],
        ],
      ),
    );
  }
}

class _CoreRow extends StatelessWidget {
  const _CoreRow({required this.core, required this.cluster});

  final CpuCore core;
  final CpuCluster cluster;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    final load = core.online == false ? null : core.load;
    return Row(
      children: [
        SizedBox(
          width: AppSizes.coreName,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'C${core.index}',
                maxLines: 1,
                style: AppTypography.rowTitle.copyWith(color: c.textPrimary),
              ),
              Text(
                core.online == false
                    ? s.coreOffline
                    : DeviceFormat.frequencyKhz(core.curKhz),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.chartCaption.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppRangeBar(
            value: load,
            accent: cluster.kind.accent,
            thick: true,
            gradient: true,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        SizedBox(
          width: AppSizes.coreLoadText,
          child: Text(
            load == null
                ? DeviceStrings.unavailable
                : '${formatDecimal(load * 100, digits: 0)}%',
            textAlign: TextAlign.end,
            maxLines: 1,
            style: AppTypography.rowTitle.copyWith(color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}
