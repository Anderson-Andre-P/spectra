import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_area_chart_card.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_stat_card.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/thermal_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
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

  static String statusLabel(String? status) => switch (status) {
    'none' => DeviceStrings.thermalNone,
    'light' => DeviceStrings.thermalLight,
    'moderate' => DeviceStrings.thermalModerate,
    'severe' => DeviceStrings.thermalSevere,
    'critical' => DeviceStrings.thermalCritical,
    'emergency' => DeviceStrings.thermalEmergency,
    'shutdown' => DeviceStrings.thermalShutdown,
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
  Widget build(BuildContext context) => DetailPage<ThermalInfo>(
    title: DeviceStrings.thermal,
    onBack: onBack,
    builder: (context, t, history) {
      final cpu = t.cpuTemperatureC;
      return [
        StatRow(
          children: [
            _card(DeviceStrings.cpu, cpu, null),
            _card(DeviceStrings.gpu, t.gpuTemperatureC, null),
          ],
        ),
        StatRow(
          children: [
            _card(DeviceStrings.battery, t.batteryTemperatureC, null),
            _card(DeviceStrings.surface, t.skinTemperatureC, null),
          ],
        ),
        if (history.isNotEmpty)
          AppAreaChartCard(
            title: DeviceStrings.cpuTemperatureChart,
            valueLabel: DeviceFormat.celsius(cpu),
            values: history,
            tone: toneFor(cpu),
          ),
        AppInfoRows(
          rows: [
            AppInfoRow(DeviceStrings.thermalStatus, statusLabel(t.status)),
            AppInfoRow(DeviceStrings.throttling, switch (t.isThrottling) {
              true => DeviceStrings.active,
              false => DeviceStrings.inactive,
              null => DeviceStrings.unavailable,
            }),
            AppInfoRow(
              DeviceStrings.monitoredZones,
              t.zoneCount?.toString() ?? DeviceStrings.unavailable,
            ),
          ],
        ),
      ];
    },
  );
}
