import '../../domain/entities/thermal_info.dart';
import 'map_reader.dart';

/// Builds a [ThermalInfo] from the native `thermal` section.
ThermalInfo thermalFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  final zones = [
    for (final z in m.maps('zones'))
      if (z.str('name') case final name?)
        if (z.decimal('temperatureC') case final t?)
          ThermalZone(name: name, temperatureC: t),
  ];
  return ThermalInfo(
    status: m.str('status'),
    isThrottling: m.boolean('isThrottling'),
    batteryTemperatureC: m.decimal('batteryTemperatureC'),
    headroom: m.decimal('headroom'),
    zones: zones,
    zoneCount: m.integer('zoneCount') ?? (zones.isEmpty ? null : zones.length),
  );
}
