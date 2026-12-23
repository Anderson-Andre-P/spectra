import 'package:equatable/equatable.dart';

/// One Wi-Fi network seen by a scan. `rssiDbm` is negative; the stronger,
/// the closer to 0. A field the phone does not report is `null`.
final class WifiNetwork extends Equatable {
  const WifiNetwork({
    this.ssid,
    this.rssiDbm,
    this.frequencyMhz,
    this.secured,
    this.connected = false,
  });

  /// `null` for a hidden network.
  final String? ssid;
  final int? rssiDbm;
  final int? frequencyMhz;

  /// `null` when the capabilities are unknown.
  final bool? secured;

  /// Whether the phone is connected to this network now.
  final bool connected;

  /// The band, from the frequency: 2.4, 5 or 6 GHz; `null` when unknown.
  double? get bandGhz => switch (frequencyMhz) {
    final f? when f >= 2400 && f < 2500 => 2.4,
    final f? when f >= 4900 && f < 5900 => 5,
    final f? when f >= 5925 && f <= 7125 => 6,
    _ => null,
  };

  @override
  List<Object?> get props => [ssid, rssiDbm, frequencyMhz, secured, connected];
}

/// One GPS reading. Before the first fix the position is `null`, while the
/// satellite counts already move.
final class GpsReading extends Equatable {
  const GpsReading({
    this.latitude,
    this.longitude,
    this.accuracyM,
    this.satellitesVisible,
    this.satellitesUsed,
  });

  final double? latitude;
  final double? longitude;

  /// Horizontal accuracy in metres (68 % confidence).
  final double? accuracyM;
  final int? satellitesVisible;
  final int? satellitesUsed;

  bool get hasFix => latitude != null && longitude != null;

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    accuracyM,
    satellitesVisible,
    satellitesUsed,
  ];
}

/// The mobile signal of one SIM slot.
final class SimSignal extends Equatable {
  const SimSignal({
    required this.slot,
    this.carrier,
    this.technology,
    this.dbm,
    this.roaming,
    this.esim,
  });

  /// 0-based slot index.
  final int slot;
  final String? carrier;

  /// `2G`, `3G`, `4G` or `5G`; `null` when unknown.
  final String? technology;
  final int? dbm;
  final bool? roaming;
  final bool? esim;

  @override
  List<Object?> get props => [slot, carrier, technology, dbm, roaming, esim];
}
