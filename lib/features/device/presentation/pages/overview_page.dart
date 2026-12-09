import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_chart_card.dart';
import '../../../../core/widgets/app_interactive.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../application/dashboard_bloc.dart';
import '../../domain/entities/cpu_info.dart';
import '../../domain/entities/dashboard_period.dart';
import '../../domain/entities/device_overview.dart';
import '../../domain/entities/reading_sample.dart';
import '../../domain/reading_history.dart';
import '../dashboard_strings.dart';
import '../device_strings.dart';
import '../widgets/device_hero_card.dart';
import '../widgets/section_view.dart';
import '../widgets/stat_row.dart';
import 'hardware_page.dart';

/// Home tab (frame 30): the phone, the period selector and a 2-column grid
/// of charts — CPU | GPU, RAM | Bateria, Temperatura | Interno over
/// Cartão SD.
class OverviewPage extends StatelessWidget {
  const OverviewPage({
    super.key,
    required this.onOpenSettings,
    required this.onOpen,
    this.testsShortcut,
  });

  /// The card below the grid that leads to the device tests (frame 37). It
  /// comes from the caller, since this feature cannot import the tests one.
  final Widget? testsShortcut;

  /// Opens the settings screen from the gear next to the title.
  final VoidCallback onOpenSettings;

  /// Opens the detail of the part a card shows.
  final ValueChanged<HardwarePart> onOpen;

  /// The two storage cards, stacked in the grid's last cell.
  static const internalCardKey = ValueKey('overview-storage-internal');
  static const sdCardKey = ValueKey('overview-storage-sd');

  /// The internal storage card's usage bar, and its filled part.
  static const storageBarKey = ValueKey('overview-storage-bar');
  static const storageFillKey = ValueKey('overview-storage-fill');

  /// The SD card's usage bar, and its filled part.
  static const sdBarKey = ValueKey('overview-sd-bar');
  static const sdFillKey = ValueKey('overview-sd-fill');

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
  });

  final Widget? testsShortcut;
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

    AppChartCard chart({
      required HardwarePart part,
      required String title,
      required String value,
      required String? unit,
      required String caption,
      required List<ReadingSeries> readings,
      required List<AppChartSeries> series,
      double? minY,
      double? maxY,
      bool unavailable = false,
    }) {
      // A reading the phone never gives says so where the plot goes
      // (frame 30b); one still gathering says it is collecting (frame 32).
      final notice = unavailable
          ? ds.unavailableHere
          : _collecting(readings)
          ? ds.collecting
          : null;
      final spoken = value == DeviceStrings.unavailable
          ? s.noReading
          : [value, ?unit].join(' ');
      return AppChartCard(
        title: title,
        icon: part.icon,
        value: value,
        unit: unit,
        caption: caption,
        series: notice != null
            // In place of a plot, the frame has no legend.
            ? [
                for (final x in series)
                  AppChartSeries(points: x.points, shade: x.shade),
              ]
            : series,
        collectingLabel: notice,
        minY: minY,
        maxY: maxY,
        startLabel: DashboardStrings.ago(period),
        endLabel: ds.now,
        semanticLabel: unavailable
            ? [title, ds.unavailableHere].join(', ')
            : ds.chartSemantics(title, spoken, period),
        onTap: () => onOpen(part),
      );
    }

    AppChartCard percent(HardwarePart part, Reading reading, String title) {
      final r = _series(reading);
      final current = r.current;
      return chart(
        part: part,
        title: title,
        value: _whole(current),
        unit: current == null ? null : '%',
        caption: ds.range(_withUnit(r.min, '%'), _withUnit(r.max, '%')),
        readings: [r],
        series: [AppChartSeries(points: r.points)],
        minY: 0,
        maxY: _percentMax,
        unavailable: dashboard.unavailable.contains(reading),
      );
    }

    // The gear's touch target reaches [_Header.overhang] past the margin;
    // the rest of the page keeps the frame's 24.
    final overhang = _Header.overhang;
    Widget inMargin(Widget child) => Padding(
      padding: EdgeInsetsDirectional.only(end: overhang),
      child: child,
    );
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.x2l,
        AppSpacing.md,
        AppSpacing.x2l - overhang,
        AppSpacing.lg,
      ),
      children: [
        _Header(
          subtitle: OverviewPage.subtitle(s, overview),
          onOpenSettings: onOpenSettings,
        ),
        ...[
          gap,
          DeviceHeroCard(
            name: overview.device?.model ?? DeviceStrings.unavailable,
            details: OverviewPage.heroDetails(s, overview),
          ),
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
          StatRow(
            children: [
              percent(
                HardwarePart.cpu,
                Reading.cpu,
                // Android 8+ gives only an estimate from the cores' speed.
                (dashboard.cpuUsageSource ?? overview.cpu?.usageSource) ==
                        CpuUsageSource.frequency
                    ? s.cpuLoadChart
                    : s.cpu,
              ),
              percent(HardwarePart.gpu, Reading.gpu, s.gpu),
            ],
          ),
          gap,
          StatRow(
            children: [
              _ram(s, ds, chart),
              percent(HardwarePart.battery, Reading.battery, s.battery),
            ],
          ),
          gap,
          StatRow(children: [_temperature(s, ds, chart), _storage(s, ds)]),
          ?(testsShortcut == null ? null : gap),
          ?testsShortcut,
        ].map(inMargin),
      ],
    );
  }

  /// RAM is stored as the percent in use; the card shows it in bytes of
  /// the phone's total: `5,2 GB`, `mín. 5,1 · máx. 5,5 GB`.
  Widget _ram(DeviceStrings s, DashboardStrings ds, _ChartBuilder chart) {
    final r = _series(Reading.ram);
    final total = overview.memory?.totalBytes;
    Quantity? bytes(double? pct) =>
        pct == null || total == null ? null : splitBytes(pct / 100 * total);
    final current = bytes(r.current);
    final (min, max) = (bytes(r.min), bytes(r.max));
    return chart(
      part: HardwarePart.memory,
      title: s.ramLabel,
      value: current?.$1 ?? DeviceStrings.unavailable,
      unit: current?.$2,
      caption: ds.range(
        // The unit once, at the end, unless the two differ.
        min == null
            ? DeviceStrings.unavailable
            : min.$2 == max?.$2
            ? min.$1
            : '${min.$1} ${min.$2}',
        max == null ? DeviceStrings.unavailable : '${max.$1} ${max.$2}',
      ),
      readings: [r],
      series: [AppChartSeries(points: r.points)],
      minY: 0,
      maxY: _percentMax,
    );
  }

  /// The CPU's temperature, with the battery's as a second line.
  Widget _temperature(
    DeviceStrings s,
    DashboardStrings ds,
    _ChartBuilder chart,
  ) {
    final cpu = _series(Reading.cpuTemp);
    final battery = _series(Reading.batteryTemp);
    final current = cpu.current;
    return chart(
      part: HardwarePart.thermal,
      title: s.temperature,
      value: _whole(current),
      unit: current == null ? null : _celsius,
      caption: ds.range(
        _withUnit(cpu.min, _celsius),
        _withUnit(cpu.max, _celsius),
      ),
      readings: [cpu, battery],
      series: [
        AppChartSeries(points: cpu.points, legend: s.cpu),
        AppChartSeries(
          points: battery.points,
          shade: AppChartShade.secondary,
          legend: s.battery,
        ),
      ],
    );
  }

  static const _celsius = '°C';

  /// Storage does not move by the minute: two half-height cards whose
  /// plot is a used / free bar — the internal storage over the SD card —
  /// together as tall as the temperature beside them.
  Widget _storage(DeviceStrings s, DashboardStrings ds) {
    final storage = overview.storage;
    return Column(
      children: [
        Expanded(
          child: _storageCard(
            key: OverviewPage.internalCardKey,
            s: s,
            title: ds.internalStorage,
            icon: HardwarePart.storage.icon,
            used: storage?.usedBytes,
            total: storage?.totalBytes,
            free: storage?.freeBytes,
            ratio: storage?.usedRatio,
            missing: null,
            ds: ds,
            bar: (OverviewPage.storageBarKey, OverviewPage.storageFillKey),
          ),
        ),
        SizedBox(height: AppSpacing.mdPlus),
        Expanded(
          child: _storageCard(
            key: OverviewPage.sdCardKey,
            s: s,
            title: s.sdCard,
            icon: Icons.sd_card,
            used: storage?.sdUsedBytes,
            total: storage?.sdTotalBytes,
            free: storage?.sdFreeBytes,
            ratio: storage?.sdUsedRatio,
            // A size the phone could not read is a dash; no card says so.
            missing: storage?.sdTotalBytes == null && storage?.hasSdCard != true
                ? ds.noSdCard
                : null,
            ds: ds,
            bar: (OverviewPage.sdBarKey, OverviewPage.sdFillKey),
          ),
        ),
      ],
    );
  }

  /// One compact storage card: `142 GB`, `de 256 GB · 114 GB livres`, or
  /// [missing] under a dash and an empty bar.
  Widget _storageCard({
    required Key key,
    required DeviceStrings s,
    required DashboardStrings ds,
    required String title,
    required IconData icon,
    required int? used,
    required int? total,
    required int? free,
    required double? ratio,
    required String? missing,
    required (Key, Key) bar,
  }) {
    final reading = missing == null && used != null ? splitBytes(used) : null;
    final caption =
        missing ??
        (total == null || free == null
            ? null
            : ds.storageCaption(formatMarketedBytes(total), formatBytes(free)));
    return AppChartCard(
      key: key,
      title: title,
      icon: icon,
      value: reading?.$1 ?? DeviceStrings.unavailable,
      unit: reading?.$2,
      caption: caption,
      compact: true,
      body: _UsageBar(
        missing == null ? ratio : null,
        barKey: bar.$1,
        fillKey: bar.$2,
      ),
      semanticLabel: [
        title,
        if (missing == null)
          reading == null ? s.noReading : '${reading.$1} ${reading.$2}',
        ?caption,
      ].join(', '),
      onTap: () => onOpen(HardwarePart.storage),
    );
  }
}

/// How full the storage is: a primary fill on the light blue track; the
/// bare track when there is nothing to measure.
class _UsageBar extends StatelessWidget {
  const _UsageBar(this.ratio, {required this.barKey, required this.fillKey});

  final double? ratio;
  final Key barKey;
  final Key fillKey;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      key: barKey,
      borderRadius: AppRadius.brFull,
      child: SizedBox(
        height: AppSizes.metricBar,
        child: ColoredBox(
          color: c.primarySubtle,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              key: fillKey,
              widthFactor: (ratio ?? 0).clamp(0, 1).toDouble(),
              heightFactor: 1,
              child: ColoredBox(color: c.primary),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _ChartBuilder = AppChartCard Function({
  required HardwarePart part,
  required String title,
  required String value,
  required String? unit,
  required String caption,
  required List<ReadingSeries> readings,
  required List<AppChartSeries> series,
  double? minY,
  double? maxY,
  bool unavailable,
});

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
