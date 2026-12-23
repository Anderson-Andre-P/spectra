import 'package:equatable/equatable.dart';

/// The battery now. Voltage in mV, current in µA (negative: discharging).
final class BatteryInfo extends Equatable {
  const BatteryInfo({
    this.levelPercent,
    this.status,
    this.plugged,
    this.health,
    this.voltageMv,
    this.currentUa,
    this.temperatureC,
    this.technology,
    this.chargeCounterUah,
    this.designCapacityMah,
    this.cycleCount,
    this.chargeFullUah,
    this.stateOfHealthPercent,
    this.chargeTimeRemainingMs,
  });

  final double? levelPercent;

  /// `charging`, `discharging`, `full`, `not_charging` or `unknown`.
  final String? status;

  /// `ac`, `usb`, `wireless` or `none`.
  final String? plugged;
  final String? health;
  final int? voltageMv;
  final int? currentUa;
  final double? temperatureC;
  final String? technology;
  final int? chargeCounterUah;
  final int? designCapacityMah;
  final int? cycleCount;
  final int? chargeFullUah;

  /// The health the battery reports itself, 1 to 100 (API 34+).
  final int? stateOfHealthPercent;

  /// Time until full while charging, as the platform estimates it.
  final int? chargeTimeRemainingMs;

  /// Power drawn (or supplied), in watts.
  double? get powerWatts {
    final (v, i) = (voltageMv, currentUa);
    return v == null || i == null ? null : (v / 1000) * (i.abs() / 1e6);
  }

  /// Current capacity in mAh.
  int? get currentCapacityMah {
    final full = chargeFullUah;
    return full == null ? null : (full / 1000).round();
  }

  /// What the battery reports itself, else its full-charge capacity against
  /// the design capacity, 0 to 100.
  double? get healthPercent {
    if (stateOfHealthPercent case final reported?) return reported.toDouble();
    final (cur, design) = (currentCapacityMah, designCapacityMah);
    return cur == null || design == null || design <= 0
        ? null
        : (cur / design * 100).clamp(0, 100).toDouble();
  }

  @override
  List<Object?> get props => [
    levelPercent,
    status,
    plugged,
    health,
    voltageMv,
    currentUa,
    temperatureC,
    technology,
    chargeCounterUah,
    designCapacityMah,
    cycleCount,
    chargeFullUah,
    stateOfHealthPercent,
    chargeTimeRemainingMs,
  ];
}
