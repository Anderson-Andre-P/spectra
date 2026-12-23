import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_bar_meter.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_gradient_scale.dart';
import '../../../../core/widgets/app_metric_tile.dart';
import '../../../../core/widgets/app_range_bar.dart';
import '../../../../core/widgets/app_segment_bar.dart';
import '../../../../core/widgets/app_sparkline.dart';
import '../../application/hardware_search_bloc.dart';
import '../../domain/entities/cpu_info.dart';
import '../../domain/entities/device_overview.dart';
import '../cpu_clusters.dart';
import '../device_strings.dart';
import '../hardware_summaries.dart';
import '../widgets/section_view.dart';
import '../widgets/stat_row.dart';
import 'thermal_page.dart';

/// The parts of the phone the hardware tab opens.
enum HardwarePart {
  cpu(Icons.memory),
  gpu(Icons.developer_board),
  memory(Icons.sd_card),
  storage(Icons.storage),
  battery(Icons.battery_std),
  display(Icons.smartphone),
  camera(Icons.photo_camera_outlined),
  thermal(Icons.thermostat);

  const HardwarePart(this.icon);

  final IconData icon;

  /// The colour of the part's tile, dot and mini chart.
  AppAccent get accent => switch (this) {
    cpu => AppAccent.blue,
    gpu => AppAccent.sky,
    memory => AppAccent.indigo,
    storage => AppAccent.slate,
    battery => AppAccent.emerald,
    display => AppAccent.amber,
    camera => AppAccent.violet,
    thermal => AppAccent.orange,
  };

  String title(DeviceStrings s) => switch (this) {
    cpu => s.cpu,
    gpu => s.gpu,
    memory => s.memory,
    storage => s.storage,
    battery => s.battery,
    display => s.display,
    camera => s.camera,
    thermal => s.thermal,
  };

  String? summary(DeviceStrings s, DeviceOverview o) => switch (this) {
    cpu => HardwareSummaries.cpu(s, o),
    gpu => HardwareSummaries.gpu(s, o),
    memory => HardwareSummaries.memory(s, o),
    storage => HardwareSummaries.storage(s, o),
    battery => HardwareSummaries.battery(s, o),
    display => HardwareSummaries.display(s, o),
    camera => HardwareSummaries.camera(s, o),
    thermal => HardwareSummaries.thermal(s, o),
  };
}

/// Hardware tab: every part of the phone as a tile with its main reading
/// and a small chart of it.
class HardwarePage extends StatelessWidget {
  const HardwarePage({super.key, required this.onOpen, this.sensorsTile});

  final ValueChanged<HardwarePart> onOpen;

  /// The sensors tile, built by the caller (it reads the sensors bloc and
  /// leads to the Sensors tab); left out when `null`. It is listed under
  /// the name [DeviceStrings.sensors].
  final Widget? sensorsTile;

  static const searchKey = ValueKey('hardware-search-button');
  static const searchFieldKey = ValueKey('hardware-search-field');

  /// The hottest and coolest temperatures the thermal scale spans.
  static const scaleMinC = 20.0;
  static const scaleMaxC = 80.0;

  /// A tile's number and unit, `—` when the phone gives none.
  static (String, String?) _number(num? v, [String? unit]) => v == null
      ? (DeviceStrings.unavailable, null)
      : (formatDecimal(v, digits: 0), unit);

  static (String, String?) _bytes(int? bytes) => switch (bytes) {
    final b? => splitBytes(b),
    null => (DeviceStrings.unavailable, null),
  };

  /// One slim bar per core, the cores of a cluster in the cluster's colour,
  /// fastest cluster first.
  static Widget _coreBars(CpuInfo cpu, AppAccent fallback) {
    final cores = <CpuCore>[];
    final accents = <AppAccent>[];
    for (final cluster in CpuCluster.group(cpu)) {
      for (final core in cluster.cores) {
        cores.add(core);
        accents.add(cluster.kind.accent);
      }
    }
    return AppBarMeter(
      accent: fallback,
      accents: accents,
      height: AppSizes.barMeterSlimHeight,
      barWidth: AppSizes.barMeterSlim,
      borderRadius: AppRadius.brSlimBar,
      minFill: AppSizes.barMeterMinFill,
      values: [for (final c in cores) c.online == false ? 0 : c.load],
    );
  }

  /// The reading and the mini chart of [part].
  static (String, String?, Widget?) tileOf(
    HardwarePart part,
    DeviceStrings s,
    DeviceOverview o,
    List<double> history,
  ) {
    final accent = part.accent;
    switch (part) {
      case HardwarePart.cpu:
        final cpu = o.cpu;
        final (v, u) = _number(cpu?.usagePercent, '%');
        return (
          v,
          u,
          cpu == null || cpu.cores.isEmpty ? null : _coreBars(cpu, accent),
        );
      case HardwarePart.gpu:
        final (v, u) = _number(o.gpu?.usagePercent, '%');
        return (
          v,
          u,
          history.length < 2
              ? null
              : AppSparkline(
                  points: history,
                  accent: accent,
                  minY: 0,
                  maxY: 100,
                  width: double.infinity,
                ),
        );
      case HardwarePart.memory:
        final (v, u) = _bytes(o.memory?.usedBytes);
        return (v, u, AppRangeBar(value: o.memory?.usedRatio, accent: accent));
      case HardwarePart.storage:
        final st = o.storage;
        final (v, u) = _bytes(st?.usedBytes);
        final (used, total) = (st?.usedBytes, st?.totalBytes);
        return (
          v,
          u,
          used == null || total == null
              ? AppRangeBar(value: null, accent: accent)
              : AppSegmentBar(
                  total: total.toDouble(),
                  segments: [
                    AppSegment(value: used.toDouble(), accent: AppAccent.blue),
                  ],
                ),
        );
      case HardwarePart.battery:
        final level = o.battery?.levelPercent;
        final (v, u) = _number(level, '%');
        return (
          v,
          u,
          AppRangeBar(
            value: level == null ? null : level / 100,
            accent: accent,
          ),
        );
      case HardwarePart.display:
        final d = o.display;
        final (v, u) = _number(d?.refreshRateHz, 'Hz');
        final brightness = d?.brightnessPercent;
        return (
          v,
          u,
          AppRangeBar(
            value: brightness == null ? null : brightness / 100,
            accent: accent,
          ),
        );
      case HardwarePart.camera:
        final cameras = o.camera?.cameras ?? const [];
        final mp = o.camera?.main?.megapixels;
        final (v, u) = _number(mp, 'MP');
        final rear = cameras.where((c) => c.facing == 'back').length;
        final front = cameras.where((c) => c.facing == 'front').length;
        return (
          v,
          u,
          rear + front == 0
              ? null
              : AppChipWrap(
                  chips: [
                    if (rear > 0) AppChip(label: s.back(rear), accent: accent),
                    if (front > 0) AppChip(label: s.front, accent: accent),
                  ],
                ),
        );
      case HardwarePart.thermal:
        final t = o.thermal?.cpuTemperatureC;
        final status = o.thermal?.status;
        // Without a CPU sensor the state is the reading, not a bare dash.
        final (v, u) = t == null && status != null
            ? (ThermalPage.statusLabel(s, status), null)
            : _number(t, '°C');
        return (
          v,
          u,
          AppGradientScale(
            position: t == null
                ? null
                : (t - scaleMinC) / (scaleMaxC - scaleMinC),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HardwareSearchBloc(),
    child: Builder(builder: _page),
  );

  Widget _page(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    final search = context.watch<HardwareSearchBloc>().state;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.hardwareTitle,
                      style: AppTypography.heading.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: s.searchHardware,
                    excludeSemantics: true,
                    child: Tooltip(
                      message: s.searchHardware,
                      child: InkResponse(
                        key: searchKey,
                        onTap: () => context.read<HardwareSearchBloc>().add(
                          const HardwareSearchToggled(),
                        ),
                        radius: AppSizes.minTouchTarget / 2,
                        child: SizedBox.square(
                          dimension: AppSizes.minTouchTarget,
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: c.primarySubtle,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(
                                dimension: AppSizes.backCircle,
                                child: Icon(
                                  search.open ? Icons.close : Icons.search,
                                  size: AppSizes.iconTopBar,
                                  color: c.primaryForeground,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (search.open)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: TextField(
                  key: searchFieldKey,
                  autofocus: true,
                  onChanged: (v) => context.read<HardwareSearchBloc>().add(
                    HardwareSearchChanged(v),
                  ),
                  decoration: InputDecoration(
                    hintText: s.searchHardware,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
            Expanded(
              child: SectionView<DeviceOverview>(
                pausable: false,
                builder: (context, overview, history) {
                  Widget tile(HardwarePart part) {
                    final (value, unit, visual) = tileOf(
                      part,
                      s,
                      overview,
                      history,
                    );
                    final summary = part.summary(s, overview);
                    final wide = part == HardwarePart.cpu;
                    return AppMetricTile(
                      key: ValueKey(part),
                      style: wide
                          ? AppMetricTileStyle.wide
                          : AppMetricTileStyle.list,
                      label: part.title(s),
                      value: value,
                      unit: unit,
                      accent: part.accent,
                      visual: visual,
                      headline: wide ? summary : null,
                      caption: wide || summary == value ? null : summary,
                      onTap: () => onOpen(part),
                    );
                  }

                  // The CPU takes a row of its own; the rest pair up in
                  // the order of the design.
                  final tiles = <(String, Widget)>[
                    for (final part in HardwarePart.values)
                      if (part != HardwarePart.cpu &&
                          part != HardwarePart.camera &&
                          part != HardwarePart.thermal)
                        (part.title(s), tile(part)),
                    (HardwarePart.thermal.title(s), tile(HardwarePart.thermal)),
                    (HardwarePart.camera.title(s), tile(HardwarePart.camera)),
                    if (sensorsTile case final sensors?) (s.sensors, sensors),
                  ];
                  final shown = [
                    for (final (name, w) in tiles)
                      if (search.matches(name)) w,
                  ];
                  final wide = search.matches(HardwarePart.cpu.title(s))
                      ? tile(HardwarePart.cpu)
                      : null;
                  final gap = SizedBox(height: AppSpacing.md);
                  if (wide == null && shown.isEmpty) {
                    return Center(
                      child: Text(
                        s.noMatches,
                        style: AppTypography.body.copyWith(color: c.textMuted),
                      ),
                    );
                  }
                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xs,
                      AppSpacing.xl,
                      AppSpacing.x2l,
                    ),
                    children: [
                      ?wide,
                      for (var i = 0; i < shown.length; i += 2) ...[
                        if (i > 0 || wide != null) gap,
                        StatRow(
                          children: [
                            shown[i],
                            if (i + 1 < shown.length) shown[i + 1],
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
