import 'package:equatable/equatable.dart';

/// Which sensors the phone has.
final class SensorsInfo extends Equatable {
  const SensorsInfo({this.total, this.available = const []});

  final int? total;

  /// Keys among `accelerometer`, `gyroscope`, `magnetometer`, `light`,
  /// `proximity`, `barometer`, `ambientTemperature`, `gravity`,
  /// `stepCounter`.
  final List<String> available;

  @override
  List<Object?> get props => [total, available];
}

/// The latest value of each live sensor: the axes (x, y, z) or one reading.
final class SensorReadings extends Equatable {
  const SensorReadings([this.values = const {}]);

  final Map<String, List<double>> values;

  List<double>? operator [](String key) => values[key];

  @override
  List<Object?> get props => [values];
}
