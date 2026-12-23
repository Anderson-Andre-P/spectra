import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_gradient_scale.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_metric_tile.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_chart_card.dart';
import '../../domain/entities/thermal_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_chart_card.dart';
import '../widgets/detail_page.dart';

/// Heat: the hottest figure, every zone on a cool-to-hot scale, the CPU's
/// last ten minutes and the system's thermal state.
class ThermalPage extends StatelessWidget {
  const ThermalPage({super.key, required this.onBack});

  final VoidCallback onBack;

  /// Cool is good news, warm needs a look, hot is a problem.
  static AppTone toneFor(double? celsius) => switch (celsius) {
    null => AppTone.neutral,
    < 40 => AppTone.success,
    < 48 => AppTone.alert,
    _ => AppTone.danger,
  };

  static String statusLabel(DeviceStrings s, String? status) =>
      switch (status) {
        'none' => s.thermalNone,
        'light' => s.thermalLight,
        'moderate' => s.thermalModerate,
        'severe' => s.thermalSevere,
        'critical' => s.thermalCritical,
        'emergency' => s.thermalEmergency,
        'shutdown' => s.thermalShutdown,
        _ => DeviceStrings.unavailable,
      };

  /// The ends of the scale a zone is marked on, in °C.
  static const scaleMin = 20.0;
  static const scaleMax = 80.0;

  /// The accent of a temperature: cool green, warm amber, hot red.
  static AppAccent accentFor(double? celsius) => switch (toneFor(celsius)) {
    AppTone.success => AppAccent.green,
    AppTone.alert => AppAccent.amber,
    AppTone.danger => AppAccent.red,
    _ => AppAccent.slate,
  };

  /// How far along the scale a temperature is, 0 to 1.
  static double scalePosition(double celsius) =>
      ((celsius - scaleMin) / (scaleMax - scaleMin)).clamp(0, 1).toDouble();

  /// The zones to show, each with its temperature: the processor, graphics,
  /// battery and surface the phone reports, then the hottest of the other
  /// kernel zones ([extra] at most).
  static List<(String, double)> zoneRows(
    DeviceStrings s,
    ThermalInfo t, {
    int extra = 4,
  }) {
    const known = [
      'cpu',
      'soc',
      'tsens',
      'gpu',
      'skin',
      'case',
      'shell',
      'quiet',
    ];
    final others = [
      for (final z in t.zones)
        if (!known.any(z.name.toLowerCase().contains)) z,
    ]..sort((a, b) => b.temperatureC.compareTo(a.temperatureC));
    return [
      if (t.cpuTemperatureC case final v?) (s.cpu, v),
      if (t.gpuTemperatureC case final v?) (s.gpu, v),
      if (t.batteryTemperatureC case final v?) (s.battery, v),
      if (t.skinTemperatureC case final v?) (s.surface, v),
      for (final z in others.take(extra)) (s.zone(z.name), z.temperatureC),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<ThermalInfo>(
      title: s.thermal,
      onBack: onBack,
      builder: (context, t, history) {
        final cpu = t.cpuTemperatureC;
        final zones = zoneRows(s, t);
        final count = t.zoneCount;
        final throttling = t.isThrottling;
        return [
          AppHeroCard(
            overline: s.cpu,
            value: cpu == null
                ? DeviceStrings.unavailable
                : formatDecimal(cpu, digits: 0),
            unit: cpu == null ? null : '°C',
            detail: [
              if (t.status != null) statusLabel(s, t.status),
              if (throttling ?? false) s.throttling,
            ].join(' · '),
            tone: AppHeroTone.orange,
            trailing: count == null
                ? null
                : AppHeroStatBox(label: s.monitoredZones, value: '$count'),
          ),
          if (zones.isNotEmpty)
            AppSectionCard(
              title: s.monitoredZones,
              trailing:
                  '${formatDecimal(scaleMin, digits: 0)} – '
                  '${DeviceFormat.celsius(scaleMax)}',
              children: [
                for (final (name, celsius) in zones)
                  _ZoneRow(name: name, celsius: celsius),
              ],
            ),
          if (history.isNotEmpty)
            DetailChartCard(
              title: s.cpuTemperatureChart,
              icon: Icons.thermostat,
              current: cpu,
              unit: '°C',
              history: history,
              window: DetailChartWindow.tenMinutes,
              accent: AppAccent.orange,
              fill: AppChartFill.all,
            ),
          Row(
            children: [
              Expanded(
                child: AppMetricTile(
                  label: s.thermalStatus,
                  value: statusLabel(s, t.status),
                  accent: accentFor(cpu),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppMetricTile(
                  label: s.throttling,
                  value: switch (throttling) {
                    true => s.active,
                    false => s.inactive,
                    null => DeviceStrings.unavailable,
                  },
                  accent: switch (throttling) {
                    true => AppAccent.red,
                    false => AppAccent.green,
                    null => AppAccent.slate,
                  },
                ),
              ),
            ],
          ),
        ];
      },
    );
  }
}

/// A zone's name and temperature over its marker on the cool-to-hot scale.
class _ZoneRow extends StatelessWidget {
  const _ZoneRow({required this.name, required this.celsius});

  final String name;
  final double celsius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = DeviceFormat.celsius(
      celsius,
      digits: celsius % 1 == 0 ? 0 : 1,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(color: c.textPrimary),
              ),
            ),
            Text(
              text,
              style: AppTypography.labelMedium.copyWith(color: c.textPrimary),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        AppGradientScale(
          position: ThermalPage.scalePosition(celsius),
          semanticLabel: '$name $text',
        ),
      ],
    );
  }
}
