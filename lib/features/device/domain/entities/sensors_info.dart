import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Which sensors the phone has.
final class SensorsInfo extends Equatable {
  const SensorsInfo({
    this.total,
    this.available = const [],
    this.names = const {},
  });

  final int? total;

  /// Keys among `accelerometer`, `gyroscope`, `magnetometer`, `light`,
  /// `proximity`, `barometer`, `ambientTemperature`, `gravity`,
  /// `stepCounter`.
  final List<String> available;

  /// The name the platform gives each sensor, by key (`BMI3 Accelerometer`).
  final Map<String, String> names;

  @override
  List<Object?> get props => [total, available, names];
}

/// The latest value of each live sensor: the axes (x, y, z) or one reading.
final class SensorReadings extends Equatable {
  const SensorReadings([this.values = const {}]);

  final Map<String, List<double>> values;

  List<double>? operator [](String key) => values[key];

  /// One number for the reading of [key], to plot: the value itself, or the
  /// length of the vector for a sensor with axes; `null` without a reading.
  double? magnitude(String key) {
    final v = values[key];
    if (v == null || v.isEmpty) return null;
    if (v.length == 1) return v.first;
    return math.sqrt(v.fold(0.0, (sum, x) => sum + x * x));
  }

  @override
  List<Object?> get props => [values];
}
