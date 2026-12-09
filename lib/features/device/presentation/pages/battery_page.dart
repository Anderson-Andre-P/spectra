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
  static String statusLabel(DeviceStrings s, String? status) =>
      switch (status) {
        'charging' => s.charging,
        'discharging' => s.discharging,
        'full' => s.full,
        'not_charging' => s.notCharging,
        _ => s.unknown,
      };

  static String healthLabel(DeviceStrings s, String? health) =>
      switch (health) {
        'good' => s.healthGood,
        'overheat' => s.healthOverheat,
        'dead' => s.healthDead,
        'over_voltage' => s.healthOverVoltage,
        'failure' => s.healthFailure,
        'cold' => s.healthCold,
        _ => s.unknown,
      };

  static String _milliamps(int? microamps) => microamps == null
      ? DeviceStrings.unavailable
      : '${formatDecimal(microamps / 1000, digits: 0)} mA';

  static String _milliampHours(int? mah) => mah == null
      ? DeviceStrings.unavailable
      : '${formatDecimal(mah, digits: 0)} mAh';

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<BatteryInfo>(
      title: s.battery,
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
                label: s.level,
                value: level == null
                    ? DeviceStrings.unavailable
                    : formatDecimal(level, digits: 0),
                unit: level == null ? null : '%',
                caption: statusLabel(s, b.status),
                progress: level == null ? null : level / 100,
                tone: AppTone.success,
              ),
              AppStatCard(
                label: s.temperature,
                value: temp == null
                    ? DeviceStrings.unavailable
                    : formatDecimal(temp),
                unit: temp == null ? null : '°C',
                caption: healthLabel(s, b.health),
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
                s.health,
                s.healthValue(
                  healthLabel(s, b.health),
                  healthPercent == null
                      ? null
                      : DeviceFormat.percent(healthPercent),
                ),
              ),
              AppInfoRow(
                s.voltage,
                voltage == null
                    ? DeviceStrings.unavailable
                    : '${formatDecimal(voltage / 1000, digits: 2)} V',
              ),
              AppInfoRow(s.current, _milliamps(b.currentUa)),
              AppInfoRow(
                s.power,
                power == null
                    ? DeviceStrings.unavailable
                    : '${formatDecimal(power)} W',
              ),
              AppInfoRow(
                s.currentCapacity,
                _milliampHours(b.currentCapacityMah),
              ),
              AppInfoRow(s.designCapacity, _milliampHours(b.designCapacityMah)),
              AppInfoRow(s.technology, DeviceFormat.text(b.technology)),
              AppInfoRow(
                s.cycles,
                b.cycleCount?.toString() ?? DeviceStrings.unavailable,
              ),
            ],
          ),
        ];
      },
    );
  }
}
