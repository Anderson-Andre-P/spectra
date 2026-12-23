import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_chart_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_equalizer.dart';
import '../../../../core/widgets/app_gradient_scale.dart';
import '../../../../core/widgets/app_interactive.dart';
import '../../../../core/widgets/app_metric_tile.dart';
import '../../../../core/widgets/app_plot_card.dart';
import '../../../../core/widgets/app_segment_bar.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_sparkline.dart';
import '../../application/dashboard_bloc.dart';
import '../../domain/entities/cpu_info.dart';
import '../../domain/entities/dashboard_period.dart';
import '../../domain/entities/device_overview.dart';
import '../../domain/entities/reading_sample.dart';
import '../../domain/entities/storage_info.dart';
import '../../domain/reading_history.dart';
import '../dashboard_strings.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/device_hero_card.dart';
import '../widgets/section_view.dart';
import '../widgets/stat_row.dart';
import 'hardware_page.dart';
import 'thermal_page.dart';

/// Home tab: the phone with its progress rings, the period selector, the CPU
/// load card, then a 2-column grid of tiles — temperature | storage (with
/// the SD card), GPU | network, display | motion, RAM | battery — and the
/// tests shortcut.
class OverviewPage extends StatelessWidget {
  const OverviewPage({
    super.key,
    required this.onOpenSettings,
    required this.onOpen,
    this.testsShortcut,
    this.networkTile,
    this.motionTile,
  });

  /// The card below the grid that leads to the device tests (frame 37). It
  /// comes from the caller, since this feature cannot import the tests one.
  final Widget? testsShortcut;

  /// The network and motion tiles: each reads a bloc of its own, which the
  /// caller provides around them. Left out when `null`.
  final Widget? networkTile;
  final Widget? motionTile;

  /// Opens the settings screen from the gear next to the title.
  final VoidCallback onOpenSettings;

  /// Opens the detail of the part a card shows.
  final ValueChanged<HardwarePart> onOpen;

  /// The two storage cards, stacked in the grid's last cell.
  static const internalCardKey = ValueKey('overview-storage-internal');
  static const sdCardKey = ValueKey('overview-storage-sd');

  /// The internal storage card's segment bar.
  static const storageBarKey = ValueKey('overview-storage-bar');

  /// The SD card's segment bar.
  static const sdBarKey = ValueKey('overview-sd-bar');

  /// The CPU load card, the temperature scale tile, the GPU equaliser tile,
  /// the display tile and the RAM and battery tiles.
  static const cpuCardKey = ValueKey('overview-cpu-load');
  static const thermalCardKey = ValueKey('overview-thermal-scale');
  static const gpuCardKey = ValueKey('overview-gpu-equalizer');
  static const displayTileKey = ValueKey('overview-display');
  static const ramTileKey = ValueKey('overview-ram');
  static const batteryTileKey = ValueKey('overview-battery');

  /// `Pixel 8 Pro · Android 15 · ligado há 3 d 14 h`.
  static String subtitle(DeviceStrings s, DeviceOverview o) {
    final uptime = o.system?.uptime;
    return s.homeSubtitle(
      o.device?.model ?? DeviceStrings.unavailable,
      s.android(o.system?.androidVersion ?? DeviceStrings.unavailable),
      uptime == null ? null : formatUptime(uptime),
    );
  }

  /// `Google · husky · Tensor G3 · 9 núcleos`.
  static String heroDetails(DeviceStrings s, DeviceOverview o) {
    final count = o.cpu?.coreCount ?? o.cpu?.cores.length;
    return [
      o.device?.manufacturerName,
      o.device?.codename,
      o.cpu?.chipset,
      count == null ? null : s.cores(count),
    ].whereType<String>().join(' · ');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: SectionView<DeviceOverview>(
        // The shell owns the overview bloc and pauses it with the app.
        pausable: false,
        builder: (context, o, _) => BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, d) => _Dashboard(
            overview: o,
            dashboard: d,
            onOpenSettings: onOpenSettings,
            onOpen: onOpen,
            testsShortcut: testsShortcut,
            networkTile: networkTile,
            motionTile: motionTile,
          ),
        ),
      ),
    ),
  );
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.overview,
    required this.dashboard,
    required this.onOpenSettings,
    required this.onOpen,
    required this.testsShortcut,
    required this.networkTile,
    required this.motionTile,
  });

  final Widget? testsShortcut;
  final Widget? networkTile;
  final Widget? motionTile;
  final DeviceOverview overview;
  final DashboardState dashboard;
  final VoidCallback onOpenSettings;
  final ValueChanged<HardwarePart> onOpen;

  static const _percentMax = 100.0;

  static const _empty = ReadingSeries(points: []);

  ReadingSeries _series(Reading r) => dashboard.series[r] ?? _empty;

  /// A whole number, or the dash when the phone gave nothing.
  static String _whole(double? v) =>
      v == null ? DeviceStrings.unavailable : formatDecimal(v, digits: 0);

  /// [_whole] with its unit, but a bare dash.
  static String _withUnit(double? v, String unit) =>
      v == null ? DeviceStrings.unavailable : '${_whole(v)} $unit';

  /// Too little to draw yet, for a reading the phone does give. A reading it
  /// never gave keeps an empty plot instead.
  static bool _collecting(Iterable<ReadingSeries> all) =>
      all.every((s) => s.collecting) && all.any((s) => s.current != null);

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final ds = DashboardStrings.of(context);
    final gap = SizedBox(height: AppSpacing.mdPlus);
    final period = dashboard.period;
    final display = _display(s);

    // The gear's touch target reaches [_Header.overhang] past the margin;
    // the rest of the page keeps the frame's 24.
    final overhang = _Header.overhang;
    Widget inMargin(Widget child) => Padding(
      padding: EdgeInsetsDirectional.only(end: overhang),
      child: child,
    );
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl - overhang,
        AppSpacing.lg,
      ),
      children: [
        _Header(
          subtitle: OverviewPage.subtitle(s, overview),
          onOpenSettings: onOpenSettings,
        ),
        ...[
          gap,
          _hero(s),
          gap,
          AppSegmentedControl<DashboardPeriod>(
            framed: true,
            options: [
              for (final p in DashboardPeriod.values)
                (p, DashboardStrings.period(p)),
            ],
            selected: period,
            onChanged: (p) =>
                context.read<DashboardBloc>().add(DashboardPeriodChanged(p)),
          ),
          gap,
          _cpuCard(context, s, ds),
          gap,
          StatRow(children: [_temperature(s, ds), _storage(s, ds)]),
          gap,
          StatRow(
            children: [_gpu(s, ds), networkTile ?? const SizedBox.shrink()],
          ),
          if (display != null || motionTile != null) ...[
            gap,
            StatRow(
              children: [
                display ?? const SizedBox.shrink(),
                motionTile ?? const SizedBox.shrink(),
              ],
            ),
          ],
          gap,
          StatRow(children: [_ram(s, ds), _battery(s, ds)]),
          ?(testsShortcut == null ? null : gap),
          ?testsShortcut,
        ].map(inMargin),
      ],
    );
  }

  /// The phone, its state and the rings of what is busy right now.
  Widget _hero(DeviceStrings s) {
    final thermal = overview.thermal?.status;
    final ram = overview.memory?.usedRatio;
    final cpu = overview.cpu?.usagePercent;
    final own =
        (dashboard.cpuUsageSource ?? overview.cpu?.usageSource) ==
        CpuUsageSource.process;
    final level = overview.battery?.levelPercent;
    String reading(double? percent) =>
        percent == null ? DeviceStrings.unavailable : '${_whole(percent)}%';
    return DeviceHeroCard(
      name: overview.device?.model ?? DeviceStrings.unavailable,
      details: OverviewPage.heroDetails(s, overview),
      status: thermal == null ? null : ThermalPage.statusLabel(s, thermal),
      statusTone: switch (thermal) {
        'none' || 'light' => AppTone.success,
        'moderate' => AppTone.alert,
        null => AppTone.neutral,
        _ => AppTone.danger,
      },
      gauges: [
        DeviceHeroGauge(
          label: own ? s.cpuOwn : s.cpu,
          reading: reading(cpu),
          value: cpu == null ? null : cpu / 100,
          accent: AppAccent.blue,
        ),
        DeviceHeroGauge(
          label: s.ramLabel,
          reading: reading(ram == null ? null : ram * 100),
          value: ram,
          accent: AppAccent.emerald,
        ),
        DeviceHeroGauge(
          label: s.battery,
          reading: reading(level),
          value: level == null ? null : level / 100,
          accent: AppAccent.amber,
        ),
      ],
    );
  }

  /// The CPU's load over the period: the reading, its range, and a chip with
  /// the clock and the cores, over the plot.
  Widget _cpuCard(BuildContext context, DeviceStrings s, DashboardStrings ds) {
    final c = context.colors;
    final r = _series(Reading.cpu);
    final current = r.current;
    // Android 8+ gives only an estimate from the cores' speed.
    final title = switch (dashboard.cpuUsageSource ??
        overview.cpu?.usageSource) {
      CpuUsageSource.frequency => s.cpuLoadChart,
      CpuUsageSource.process => s.cpuOwnChart,
      _ => s.cpu,
    };
    final unavailable = dashboard.unavailable.contains(Reading.cpu);
    final notice = unavailable
        ? ds.unavailableHere
        : _collecting([r])
        ? ds.collecting
        : null;
    final spoken = current == null ? s.noReading : '${_whole(current)} %';
    final count = overview.cpu?.coreCount ?? overview.cpu?.cores.length;
    final clock = _averageClock(overview.cpu);
    final chip = [
      ?clock,
      if (count != null && count > 0) s.cores(count),
    ].join(' · ');
    return AppPlotCard(
      key: OverviewPage.cpuCardKey,
      title: '$title · ${DashboardStrings.period(dashboard.period)}',
      trailing: chip.isEmpty ? null : AppChip(label: chip),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _whole(current),
                style: AppTypography.dashboardHeadline.copyWith(
                  color: c.textPrimary,
                ),
              ),
              if (current != null) ...[
                SizedBox(width: AppSpacing.xs),
                Text(
                  '%',
                  style: AppTypography.dashboardUnit.copyWith(
                    color: c.textMuted,
                  ),
                ),
              ],
            ],
          ),
          Text(
            ds.range(_withUnit(r.min, '%'), _withUnit(r.max, '%')),
            style: AppTypography.chartCaption.copyWith(color: c.textMuted),
          ),
        ],
      ),
      series: [AppChartSeries(points: r.points)],
      minY: 0,
      maxY: _percentMax,
      fill: true,
      grid: false,
      height: AppSizes.chartHome,
      notice: notice,
      semanticLabel: unavailable
          ? [title, ds.unavailableHere].join(', ')
          : ds.chartSemantics(title, spoken, dashboard.period),
      onTap: () => onOpen(HardwarePart.cpu),
    );
  }

  /// `2,1 GHz`: the mean current clock of the online cores, `null` when the
  /// phone gives none.
  static String? _averageClock(CpuInfo? cpu) {
    final cur = [
      for (final c in cpu?.cores ?? const <CpuCore>[])
        if (c.online != false) ?c.curKhz,
    ];
    if (cur.isEmpty) return null;
    return formatFrequencyKhz(cur.reduce((a, b) => a + b) / cur.length);
  }

  /// Where the CPU is on the thermal scale (the battery when the phone
  /// hides the CPU sensor), with the state and the period's range.
  Widget _temperature(DeviceStrings s, DashboardStrings ds) {
    final cpu = _series(Reading.cpuTemp);
    final battery = _series(Reading.batteryTemp);
    // Most phones hide the CPU sensor: the headline falls back to the battery's.
    final fromBattery = cpu.current == null && battery.current != null;
    final lead = fromBattery ? battery : cpu;
    final temp = lead.current;
    final status = overview.thermal?.status;
    return AppMetricTile(
      key: OverviewPage.thermalCardKey,
      style: AppMetricTileStyle.dashboard,
      label: s.temperature,
      value: _whole(temp),
      unit: temp == null ? null : _celsius,
      visual: AppGradientScale(
        position: temp == null
            ? null
            : (temp - HardwarePage.scaleMinC) /
                  (HardwarePage.scaleMaxC - HardwarePage.scaleMinC),
      ),
      caption: [
        if (temp != null)
          '${fromBattery ? s.battery : s.cpu} ${_whole(temp)} $_celsius',
        if (status != null) ThermalPage.statusLabel(s, status),
      ].join(' · '),
      semanticLabel: [
        s.temperature,
        if (temp == null) s.noReading else '${_whole(temp)} $_celsius',
      ].join(', '),
      onTap: () => onOpen(HardwarePart.thermal),
    );
  }

  static const _celsius = '°C';

  /// The GPU's use with its last readings as an equaliser.
  Widget _gpu(DeviceStrings s, DashboardStrings ds) {
    final gpu = _series(Reading.gpu);
    final load = gpu.current;
    final levels = [
      for (final p
          in gpu.points.reversed.take(_equalizerBars).toList().reversed)
        (p ?? 0) / _percentMax,
    ];
    final unavailable = dashboard.unavailable.contains(Reading.gpu);
    final freq = overview.gpu?.frequencyMhz;
    // `Mali-G715 (rev 1)`: the tile keeps the name, not the revision.
    final renderer = DeviceFormat.gpuName(overview.gpu?.renderer);
    return AppMetricTile(
      key: OverviewPage.gpuCardKey,
      style: AppMetricTileStyle.dashboard,
      label: s.gpu,
      value: _whole(load),
      unit: load == null ? null : '%',
      // No bars to draw while the phone gives no reading.
      visual: gpu.points.every((p) => p == null)
          ? null
          : AppEqualizer(
              levels: levels,
              accent: AppAccent.sky,
              height: AppSizes.equalizerHome,
            ),
      caption: unavailable
          ? [ds.unavailableHere, ?renderer].join(' · ')
          : [
              ?renderer,
              if (freq != null) DeviceFormat.frequencyMhz(freq),
              if (gpu.min != null || gpu.max != null)
                ds.range(_withUnit(gpu.min, '%'), _withUnit(gpu.max, '%')),
            ].join(' · '),
      semanticLabel: [
        s.gpu,
        if (load == null) s.noReading else '${_whole(load)} %',
      ].join(', '),
      onTap: () => onOpen(HardwarePart.gpu),
    );
  }

  /// How many of the GPU's latest readings the equaliser shows.
  static const _equalizerBars = 12;

  /// The screen at a glance: its refresh rate, with the brightness as a bar.
  /// Nothing when the phone reports no display.
  Widget? _display(DeviceStrings s) {
    final d = overview.display;
    if (d == null) return null;
    final rate = d.refreshRateHz;
    final brightness = d.brightnessPercent;
    final (w, h) = (d.widthPx, d.heightPx);
    return AppMetricTile(
      key: OverviewPage.displayTileKey,
      style: AppMetricTileStyle.dashboard,
      label: s.display,
      value: rate == null ? DeviceStrings.unavailable : _whole(rate),
      unit: rate == null ? null : 'Hz',
      accent: AppAccent.amber,
      visual: AppSegmentBar(
        total: brightness == null ? null : _percentMax,
        segments: [
          if (brightness != null)
            AppSegment(value: brightness, accent: AppAccent.amber),
        ],
      ),
      caption: [
        if (w != null && h != null) '$w × $h',
        if (brightness != null) '${_whole(brightness)}%',
      ].join(' · '),
      onTap: () => onOpen(HardwarePart.display),
    );
  }

  /// RAM is stored as the percent in use; the tile shows it in bytes of
  /// the phone's total: `5,2 GB`, `mín. 5,1 · máx. 5,5 GB`, over its history.
  Widget _ram(DeviceStrings s, DashboardStrings ds) {
    final r = _series(Reading.ram);
    final total = overview.memory?.totalBytes;
    Quantity? bytes(double? pct) =>
        pct == null || total == null ? null : splitBytes(pct / 100 * total);
    final current = bytes(r.current);
    final (min, max) = (bytes(r.min), bytes(r.max));
    return AppMetricTile(
      key: OverviewPage.ramTileKey,
      style: AppMetricTileStyle.dashboard,
      label: s.ramLabel,
      value: current?.$1 ?? DeviceStrings.unavailable,
      unit: current?.$2,
      accent: AppAccent.indigo,
      visual: _history(r, AppAccent.indigo, minY: 0, maxY: _percentMax),
      caption: ds.range(
        // The unit once, at the end, unless the two differ.
        min == null
            ? DeviceStrings.unavailable
            : min.$2 == max?.$2
            ? min.$1
            : '${min.$1} ${min.$2}',
        max == null ? DeviceStrings.unavailable : '${max.$1} ${max.$2}',
      ),
      onTap: () => onOpen(HardwarePart.memory),
    );
  }

  Widget _battery(DeviceStrings s, DashboardStrings ds) {
    final r = _series(Reading.battery);
    final level = r.current;
    return AppMetricTile(
      key: OverviewPage.batteryTileKey,
      style: AppMetricTileStyle.dashboard,
      label: s.battery,
      value: _whole(level),
      unit: level == null ? null : '%',
      accent: AppAccent.emerald,
      visual: _history(r, AppAccent.emerald, minY: 0, maxY: _percentMax),
      // The unit once, at the end: `min. 98 · max. 100 %`.
      caption: ds.range(
        r.min == null ? DeviceStrings.unavailable : _whole(r.min),
        _withUnit(r.max, '%'),
      ),
      onTap: () => onOpen(HardwarePart.battery),
    );
  }

  /// The period's readings as a line the width of the tile; a bare track of
  /// the same height while there are too few to draw.
  Widget _history(
    ReadingSeries r,
    AppAccent accent, {
    double? minY,
    double? maxY,
  }) => r.collecting
      ? SizedBox(height: AppSizes.sparkline)
      : AppSparkline(
          points: r.points,
          accent: accent,
          minY: minY,
          maxY: maxY,
          width: double.infinity,
          curved: true,
        );

  /// Storage does not move by the minute: the internal storage as a used /
  /// free bar and, under it, the SD card the same way.
  Widget _storage(DeviceStrings s, DashboardStrings ds) {
    final storage = overview.storage;
    final reading = storage?.usedBytes == null
        ? null
        : splitBytes(storage!.usedBytes!);
    final (total, free) = (storage?.totalBytes, storage?.freeBytes);
    final caption = total == null || free == null
        ? null
        : ds.storageCaption(formatMarketedBytes(total), formatBytes(free));
    return AppMetricTile(
      key: OverviewPage.internalCardKey,
      style: AppMetricTileStyle.dashboard,
      label: s.storage,
      value: reading?.$1 ?? DeviceStrings.unavailable,
      unit: reading?.$2,
      accent: AppAccent.slate,
      visual: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _storageBar(
            key: OverviewPage.storageBarKey,
            used: storage?.usedBytes,
            total: total,
          ),
          if (caption != null) ...[
            SizedBox(height: AppSpacing.sm),
            _Caption(caption),
          ],
          SizedBox(height: AppSpacing.md),
          _sdCard(s, ds, storage),
        ],
      ),
      semanticLabel: [
        s.storage,
        reading == null ? s.noReading : '${reading.$1} ${reading.$2}',
        ?caption,
      ].join(', '),
      onTap: () => onOpen(HardwarePart.storage),
    );
  }

  Widget _storageBar({required Key key, int? used, int? total}) =>
      AppSegmentBar(
        key: key,
        total: total?.toDouble(),
        segments: [
          if (used != null)
            AppSegment(value: used.toDouble(), accent: AppAccent.blue),
        ],
      );

  /// The SD card under the internal storage: its name, its bar and what is
  /// used, or that there is none.
  Widget _sdCard(DeviceStrings s, DashboardStrings ds, StorageInfo? storage) {
    final used = storage?.sdUsedBytes;
    final total = storage?.sdTotalBytes;
    final free = storage?.sdFreeBytes;
    // A size the phone could not read is a dash; no card says so.
    final missing = total == null && storage?.hasSdCard != true;
    final caption = missing
        ? ds.noSdCard
        : total == null || free == null
        ? null
        : ds.storageCaption(formatMarketedBytes(total), formatBytes(free));
    return Column(
      key: OverviewPage.sdCardKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SubLabel(s.sdCard),
        SizedBox(height: AppSpacing.xs),
        _storageBar(
          key: OverviewPage.sdBarKey,
          used: missing ? null : used,
          total: missing ? null : total,
        ),
        if (caption != null) ...[
          SizedBox(height: AppSpacing.xs),
          _Caption(caption),
        ],
      ],
    );
  }
}

/// A muted caption line in a tile's body.
class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.chartCaption.copyWith(color: context.colors.textMuted),
  );
}

/// The small caps name of the SD card inside the storage tile.
class _SubLabel extends StatelessWidget {
  const _SubLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.tileLabel.copyWith(color: context.colors.textMuted),
  );
}

/// "Spectra", the subtitle under it and the round gear at the top right.
class _Header extends StatelessWidget {
  const _Header({required this.subtitle, required this.onOpenSettings});

  final String subtitle;
  final VoidCallback onOpenSettings;

  /// How far the gear's 44 × 44 target reaches past its 40 circle on each
  /// side. The header is that much wider than the page margin allows, so
  /// the whole target is inside it (a tap outside a parent's bounds is
  /// never delivered) while the circle stays where the frame draws it.
  /// Zero on a screen wide enough to scale the circle past the target.
  static double get overhang =>
      math.max(0, (AppSizes.minTouchTarget - AppSizes.iconBox) / 2);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            end: AppSizes.iconBox + AppSpacing.sm + overhang,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DeviceStrings.appName,
                style: AppTypography.homeTitle.copyWith(color: c.textPrimary),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                subtitle,
                style: AppTypography.homeLine.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          top: AppSpacing.xs - overhang,
          end: 0,
          child: _Gear(onTap: onOpenSettings),
        ),
      ],
    );
  }
}

class _Gear extends StatelessWidget {
  const _Gear({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: DeviceStrings.of(context).settings,
      child: Semantics(
        button: true,
        child: AppInteractive(
          onTap: onTap,
          borderRadius: AppRadius.brFull,
          surface: (_) =>
              (color: c.card, border: c.border, shadows: const <BoxShadow>[]),
          builder: (context, _) => SizedBox.square(
            dimension: AppSizes.iconBox,
            child: Icon(
              Icons.settings_outlined,
              size: AppSizes.iconTopBar,
              color: c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
