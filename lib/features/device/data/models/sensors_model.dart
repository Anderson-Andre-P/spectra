import '../../domain/entities/sensors_info.dart';
import 'map_reader.dart';

/// Builds [SensorsInfo] from the native `sensors` section.
SensorsInfo sensorsFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return SensorsInfo(
    total: m.integer('total'),
    available: m.strings('available'),
    names: {
      for (final MapEntry(:key, :value) in switch (raw['names']) {
        final Map<Object?, Object?> names => names.entries,
        _ => const <MapEntry<Object?, Object?>>[],
      })
        if (key is String && value is String) key: value,
    },
  );
}

/// Builds [SensorReadings] from one event of the sensor stream.
SensorReadings readingsFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return SensorReadings({
    for (final key in raw.keys)
      if (m.doubles(key) case final v when v.isNotEmpty) key: v,
  });
}
