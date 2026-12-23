import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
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
        return [
          AppHeroCard(
            overline: s.cores(cpu.cores.length),
            value: '${clusters.length}',
            detail: clusters.isEmpty
                ? null
                : [
                    s.clusters(clusters.length),
                    clusters.map((c) => c.cores.length).join(' + '),
                    if (average != null)
                      '${s.average} ${formatDecimal(average, digits: 0)}%',
                  ].join(' · '),
          ),
          for (final cluster in clusters)
            AppSectionCard(
              title: cluster.kind.label(s),
              children: [
                if (cluster.maxKhz != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppChip(
                      label: DeviceFormat.frequencyKhz(cluster.maxKhz),
                      accent: cluster.kind.accent,
                    ),
                  ),
                for (final core in cluster.cores)
                  _CoreRow(core: core, cluster: cluster),
              ],
            ),
        ];
      },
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
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.coreName(core.index, armCoreName(core.part)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(color: c.textPrimary),
              ),
              Text(
                core.online == false
                    ? s.coreOffline
                    : DeviceFormat.frequencyKhz(core.curKhz),
                maxLines: 1,
                style: AppTypography.chartCaption.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 4,
          child: AppRangeBar(value: load, accent: cluster.kind.accent),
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
            style: AppTypography.labelMedium.copyWith(color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}
