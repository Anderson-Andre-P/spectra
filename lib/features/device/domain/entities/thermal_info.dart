import 'package:equatable/equatable.dart';

/// A temperature sensor of the kernel.
final class ThermalZone extends Equatable {
  const ThermalZone({required this.name, required this.temperatureC});

  final String name;
  final double temperatureC;

  @override
  List<Object?> get props => [name, temperatureC];
}

/// Heat: the system's thermal state and what the sensors read.
final class ThermalInfo extends Equatable {
  const ThermalInfo({
    this.status,
    this.isThrottling,
    this.batteryTemperatureC,
    this.zones = const [],
    this.zoneCount,
    this.headroom,
  });

  /// `none`, `light`, `moderate`, `severe`, `critical`, `emergency` or
  /// `shutdown`; `null` before Android 10.
  final String? status;
  final bool? isThrottling;
  final double? batteryTemperatureC;
  final List<ThermalZone> zones;
  final int? zoneCount;

  /// How close the phone is to severe throttling, 0 cold to 1 at the limit
  /// (`PowerManager.getThermalHeadroom`); `null` when the platform gives no
  /// estimate.
  final double? headroom;

  /// The hottest zone whose name contains one of [hints], else `null`.
  double? zoneTemperature(List<String> hints) {
    double? best;
    for (final z in zones) {
      final name = z.name.toLowerCase();
      if (hints.any(name.contains) && (best == null || z.temperatureC > best)) {
        best = z.temperatureC;
      }
    }
    return best;
  }

  /// The processor temperature: a cpu zone, else the hottest zone.
  double? get cpuTemperatureC =>
      zoneTemperature(const ['cpu', 'soc', 'tsens']) ?? _hottest;

  double? get gpuTemperatureC => zoneTemperature(const ['gpu']);

  double? get skinTemperatureC =>
      zoneTemperature(const ['skin', 'case', 'shell', 'quiet']);

  double? get _hottest {
    double? best;
    for (final z in zones) {
      if (best == null || z.temperatureC > best) best = z.temperatureC;
    }
    return best;
  }

  @override
  List<Object?> get props => [
    status,
    isThrottling,
    batteryTemperatureC,
    zones,
    zoneCount,
    headroom,
  ];
}
