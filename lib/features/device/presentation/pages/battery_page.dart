import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_stat_card.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../domain/entities/battery_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';
import '../widgets/stat_row.dart';

/// Battery: level, temperature, health and electrical readings.
class BatteryPage extends StatelessWidget {
  const BatteryPage({super.key, required this.onBack});

  final VoidCallback onBack;

  /// The charging state in words.
  static String statusLabel(String? status) => switch (status) {
    'charging' => DeviceStrings.charging,
    'discharging' => DeviceStrings.discharging,
    'full' => DeviceStrings.full,
    'not_charging' => DeviceStrings.notCharging,
    _ => DeviceStrings.unknown,
  };

  static String healthLabel(String? health) => switch (health) {
    'good' => DeviceStrings.healthGood,
    'overheat' => DeviceStrings.healthOverheat,
    'dead' => DeviceStrings.healthDead,
    'over_voltage' => DeviceStrings.healthOverVoltage,
    'failure' => DeviceStrings.healthFailure,
    'cold' => DeviceStrings.healthCold,
    _ => DeviceStrings.unknown,
  };

  static String _milliamps(int? microamps) => microamps == null
      ? DeviceStrings.unavailable
      : '${formatDecimal(microamps / 1000, digits: 0)} mA';

  static String _milliampHours(int? mah) => mah == null
      ? DeviceStrings.unavailable
      : '${formatDecimal(mah, digits: 0)} mAh';

  @override
  Widget build(BuildContext context) => DetailPage<BatteryInfo>(
    title: DeviceStrings.battery,
    onBack: onBack,
    builder: (context, b, history) {
      final level = b.levelPercent;
      final temp = b.temperatureC;
      final healthPercent = b.healthPercent;
      final voltage = b.voltageMv;
      final power = b.powerWatts;
      return [
        StatRow(
          children: [
            AppStatCard(
              label: DeviceStrings.level,
              value: level == null
                  ? DeviceStrings.unavailable
                  : formatDecimal(level, digits: 0),
              unit: level == null ? null : '%',
              caption: statusLabel(b.status),
              progress: level == null ? null : level / 100,
              tone: AppTone.success,
            ),
            AppStatCard(
              label: DeviceStrings.temperature,
              value: temp == null
                  ? DeviceStrings.unavailable
                  : formatDecimal(temp),
              unit: temp == null ? null : '°C',
              caption: healthLabel(b.health),
              progress: temp == null
                  ? null
                  : (temp / 60).clamp(0, 1).toDouble(),
              tone: AppTone.alert,
            ),
          ],
        ),
        AppInfoRows(
          rows: [
            AppInfoRow(
              DeviceStrings.health,
              DeviceStrings.healthValue(
                healthLabel(b.health),
                healthPercent == null
                    ? null
                    : DeviceFormat.percent(healthPercent),
              ),
            ),
            AppInfoRow(
              DeviceStrings.voltage,
              voltage == null
                  ? DeviceStrings.unavailable
                  : '${formatDecimal(voltage / 1000, digits: 2)} V',
            ),
            AppInfoRow(DeviceStrings.current, _milliamps(b.currentUa)),
            AppInfoRow(
              DeviceStrings.power,
              power == null
                  ? DeviceStrings.unavailable
                  : '${formatDecimal(power)} W',
            ),
            AppInfoRow(
              DeviceStrings.currentCapacity,
              _milliampHours(b.currentCapacityMah),
            ),
            AppInfoRow(
              DeviceStrings.designCapacity,
              _milliampHours(b.designCapacityMah),
            ),
            AppInfoRow(
              DeviceStrings.technology,
              DeviceFormat.text(b.technology),
            ),
            AppInfoRow(
              DeviceStrings.cycles,
              b.cycleCount?.toString() ?? DeviceStrings.unavailable,
            ),
          ],
        ),
      ];
    },
  );
}
