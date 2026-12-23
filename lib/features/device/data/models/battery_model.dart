import '../../domain/entities/battery_info.dart';
import 'map_reader.dart';

/// Builds a [BatteryInfo] from the native `battery` section.
BatteryInfo batteryFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return BatteryInfo(
    levelPercent: m.decimal('levelPercent'),
    status: m.str('status'),
    plugged: m.str('plugged'),
    health: m.str('health'),
    voltageMv: m.integer('voltageMv'),
    currentUa: m.integer('currentUa'),
    temperatureC: m.decimal('temperatureC'),
    technology: m.str('technology'),
    chargeCounterUah: m.integer('chargeCounterUah'),
    designCapacityMah: m.integer('designCapacityMah'),
    cycleCount: m.integer('cycleCount'),
    chargeFullUah: m.integer('chargeFullUah'),
    stateOfHealthPercent: m.integer('stateOfHealthPercent'),
    chargeTimeRemainingMs: m.integer('chargeTimeRemainingMs'),
  );
}
