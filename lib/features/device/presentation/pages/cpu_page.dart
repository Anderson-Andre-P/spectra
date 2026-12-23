import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_bar_meter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chart_card.dart';
import '../../../../core/widgets/app_plot_card.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../../../core/widgets/app_range_bar.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../application/dashboard_bloc.dart';
import '../../application/section_bloc.dart';
import '../../domain/entities/cpu_info.dart';
import '../../domain/entities/reading_sample.dart';
import '../dashboard_strings.dart';
import '../cpu_clusters.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_chart_card.dart';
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

  /// The rule of the Home's card: after [DashboardBloc.unavailableAfter]
  /// reads, none with a value or a source, the phone does not give it.
  static bool _neverGiven(
    BuildContext context,
    CpuInfo cpu,
    List<double> history,
  ) {
    final reads = context.select((SectionBloc<CpuInfo> b) => b.state.reads);
    return reads >= DashboardBloc.unavailableAfter &&
        history.isEmpty &&
        cpu.usagePercent == null &&
        cpu.usageSource == null;
  }

  /// A cluster's name and how many cores it has: `Prime · 1`.
  static String clusterTitle(DeviceStrings s, CpuCluster c) =>
      '${c.kind.label(s)} · ${c.cores.length}';

  /// The mean current clock of the online cores, `''` when none is known.
  static String _average(CpuInfo cpu) {
    final cur = cpu.cores
        .where((c) => c.online != false)
        .map((c) => c.curKhz)
        .whereType<int>()
        .toList();
    if (cur.isEmpty) return '';
    return formatFrequencyKhz(cur.reduce((a, b) => a + b) / cur.length);
  }

  /// The CPU's temperature in a box at the end of the hero: the battery's
  /// when the phone hides the CPU sensor, nothing when it gives neither.
  static Widget? _temperature(BuildContext context, DeviceStrings s) {
    final series = context.select((DashboardBloc b) => b.state.series);
    final cpu = series[Reading.cpuTemp]?.current;
    final battery = series[Reading.batteryTemp]?.current;
    final value = cpu ?? battery;
    if (value == null) return null;
    return AppHeroStatBox(
      label: cpu == null ? s.battery : s.tempShort,
      value: '${formatDecimal(value, digits: 0)}°C',
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<CpuInfo>(
      title: s.cpu,
      onBack: onBack,
      builder: (context, cpu, history) {
        final clusters = CpuCluster.group(cpu);
        final lanes = context.select((SectionBloc<CpuInfo> b) => b.state.lanes);
        final usage = cpu.usagePercent;
        final count = cpu.coreCount ?? cpu.cores.length;
        final average = _average(cpu);
        return [
          AppHeroCard(
            overline: cpu.chipset ?? s.cpu,
            value: usage == null
                ? DeviceStrings.unavailable
                : formatDecimal(usage, digits: 0),
            unit: usage == null ? null : '%',
            detail: [
              if (cpu.usageSource == CpuUsageSource.process) s.cpuOwnCaption,
              if (count > 0) s.cores(count),
              if (average.isNotEmpty) average,
            ].join(' · '),
            liveLabel: s.live,
            trailing: _temperature(context, s),
          ),
          if (cpu.cores.isNotEmpty)
            AppSectionCard(
              title: s.coresLive,
              trailing: s.loadAndClock,
              children: [
                if (!cpu.cores.any((c) => c.load != null || c.curKhz != null))
                  _Notice(DashboardStrings.of(context).unavailableHere)
                else ...[
                  _CoreBars(clusters: clusters),
                  Wrap(
                    spacing: AppSpacing.mdPlus,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final c in clusters)
                        _ClusterKey(label: clusterTitle(s, c), kind: c.kind),
                    ],
                  ),
                ],
              ],
            ),
          if (clusters.length > 1 && _hasPlot(lanes))
            AppPlotCard(
              title: DetailChartWindow.minute.titled(s.loadByCluster),
              trailing: AppPlotCard.unit(context, '%'),
              minY: 0,
              maxY: 100,
              height: AppSizes.chartPlotLanes,
              semanticLabel: s.loadByCluster,
              series: [
                for (final (i, c) in clusters.indexed)
                  if (i < lanes.length)
                    AppChartSeries(
                      points: lanes[i],
                      accent: c.kind.accent,
                      legend: c.kind.label(s),
                    ),
              ],
            )
          else
            DetailChartCard(
              unavailableLabel: _neverGiven(context, cpu, history)
                  ? DashboardStrings.of(context).unavailableHere
                  : null,
              // Android 8+ gives only an estimate from the cores' speed.
              title: switch (cpu.usageSource) {
                CpuUsageSource.frequency => s.cpuLoadChart,
                CpuUsageSource.process => s.cpuOwnChart,
                _ => s.cpuUsageChart,
              },
              current: cpu.usagePercent,
              unit: '%',
              history: history,
              window: DetailChartWindow.minute,
              minY: 0,
              maxY: 100,
            ),
          if (clusters.any((c) => c.maxKhz != null))
            AppSectionCard(
              title: s.frequency,
              children: [for (final c in clusters) _FrequencyRow(cluster: c)],
            ),
          AppSpecGrid(
            specs: [
              (
                s.architecture,
                switch (cpu.is64Bit) {
                  true => s.bit64,
                  false => s.bit32,
                  null => DeviceStrings.unavailable,
                },
              ),
              (s.coresLabel, coreLayout(cpu)),
              (s.governor, DeviceFormat.text(cpu.governor)),
              (s.abis, DeviceFormat.list(cpu.abis)),
            ],
          ),
          if (cpu.cores.isNotEmpty)
            AppCard(
              padding: EdgeInsets.zero,
              child: AppListTile(
                leading: const AppIconBox(icon: Icons.show_chart),
                title: s.perCoreFrequency,
                subtitle: s.seeAllCores(cpu.cores.length),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenCores,
              ),
            ),
        ];
      },
    );
  }

  /// Two readings with a value in some lane: a line to draw.
  static bool _hasPlot(List<List<double?>> lanes) =>
      lanes.any((l) => l.length > 1 && l.any((v) => v != null));
}

/// One slim vertical bar per core, the cores of a cluster in the cluster's
/// colour, side by side in cluster order: the load above, the core's index
/// and its clock below.
class _CoreBars extends StatelessWidget {
  const _CoreBars({required this.clusters});

  final List<CpuCluster> clusters;

  @override
  Widget build(BuildContext context) {
    final cores = [for (final c in clusters) ...c.cores];
    final accents = [
      for (final c in clusters)
        for (final _ in c.cores) c.kind.accent,
    ];
    double? load(CpuCore core) => core.online == false ? 0 : core.load;
    return AppBarMeter(
      accents: accents,
      gradient: true,
      values: [for (final core in cores) load(core)],
      topLabels: [
        for (final core in cores)
          switch (load(core)) {
            final v? => formatDecimal(v * 100, digits: 0),
            null => DeviceStrings.unavailable,
          },
      ],
      labels: [for (final core in cores) 'C${core.index}'],
      subLabels: [
        for (final core in cores)
          switch (core.curKhz) {
            final khz? when core.online != false => formatDecimal(
              khz / 1000000,
              digits: 2,
            ),
            _ => DeviceStrings.unavailable,
          },
      ],
    );
  }
}

/// The card's body when the phone gives neither a load nor a clock per core.
class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.chartCaption.copyWith(
          color: context.colors.textMuted,
        ),
      ),
    ),
  );
}

class _ClusterKey extends StatelessWidget {
  const _ClusterKey({required this.label, required this.kind});

  final String label;
  final CpuClusterKind kind;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.accent(kind.accent),
          shape: BoxShape.circle,
        ),
        child: SizedBox.square(dimension: AppSizes.tileDot),
      ),
      SizedBox(width: AppSpacing.xsPlus),
      Text(
        label,
        style: AppTypography.chartCaption.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    ],
  );
}

/// A cluster's name, its current top clock, a bar between its floor and
/// ceiling and the range in words.
class _FrequencyRow extends StatelessWidget {
  const _FrequencyRow({required this.cluster});

  final CpuCluster cluster;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final (lo, hi, cur) = (cluster.minKhz, cluster.maxKhz, cluster.currentKhz);
    final span = lo == null || hi == null ? 0 : hi - lo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppLegendRow(
          name: cluster.kind.label(s),
          value: DeviceFormat.frequencyKhz(cur),
          accent: cluster.kind.accent,
        ),
        SizedBox(height: AppSpacing.sm),
        AppRangeBar(
          accent: cluster.kind.accent,
          marker: true,
          value: cur == null || lo == null || span <= 0
              ? null
              : (cur - lo) / span,
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          s.minMax(
            DeviceFormat.frequencyKhz(lo),
            DeviceFormat.frequencyKhz(hi),
          ),
          style: AppTypography.chartCaption.copyWith(
            color: context.colors.textMuted,
          ),
        ),
      ],
    );
  }
}
