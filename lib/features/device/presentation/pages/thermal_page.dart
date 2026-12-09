import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_stat_card.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/thermal_info.dart';
import '../device_strings.dart';
import '../widgets/detail_chart_card.dart';
import '../widgets/detail_page.dart';
import '../widgets/stat_row.dart';

/// Heat: the main temperatures, the CPU's last ten minutes and the
/// system's thermal state.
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

  static Widget _card(String label, double? celsius, String? caption) =>
      AppStatCard(
        label: label,
        value: celsius == null
            ? DeviceStrings.unavailable
            : formatDecimal(celsius, digits: 0),
        unit: celsius == null ? null : '°C',
        caption: caption,
        progress: celsius == null
            ? null
            : (celsius / 80).clamp(0, 1).toDouble(),
        tone: toneFor(celsius),
      );

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<ThermalInfo>(
      title: s.thermal,
      onBack: onBack,
      builder: (context, t, history) {
        final cpu = t.cpuTemperatureC;
        return [
          StatRow(
            children: [
              _card(s.cpu, cpu, null),
              _card(s.gpu, t.gpuTemperatureC, null),
            ],
          ),
          StatRow(
            children: [
              _card(s.battery, t.batteryTemperatureC, null),
              _card(s.surface, t.skinTemperatureC, null),
            ],
          ),
          if (history.isNotEmpty)
            DetailChartCard(
              title: s.cpuTemperatureChart,
              icon: Icons.thermostat,
              tone: toneFor(cpu),
              current: cpu,
              unit: '°C',
              history: history,
              window: DetailChartWindow.tenMinutes,
            ),
          AppInfoRows(
            rows: [
              AppInfoRow(s.thermalStatus, statusLabel(s, t.status)),
              AppInfoRow(s.throttling, switch (t.isThrottling) {
                true => s.active,
                false => s.inactive,
                null => DeviceStrings.unavailable,
              }),
              AppInfoRow(
                s.monitoredZones,
                t.zoneCount?.toString() ?? DeviceStrings.unavailable,
              ),
            ],
          ),
        ];
      },
    );
  }
}
