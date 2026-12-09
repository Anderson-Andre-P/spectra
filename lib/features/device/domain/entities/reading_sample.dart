import 'package:equatable/equatable.dart';

/// A reading the Home dashboard plots over time.
enum Reading { cpu, gpu, ram, battery, cpuTemp, batteryTemp }

/// What the phone reported at one instant; `null` is a reading it could not
/// give. RAM is the percent in use.
final class ReadingSample extends Equatable {
  const ReadingSample({required this.at, required this.values});

  final DateTime at;
  final Map<Reading, double?> values;

  @override
  List<Object?> get props => [at, values];
}
