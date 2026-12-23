import 'package:equatable/equatable.dart';

/// The Wi-Fi link, when connected and readable.
final class WifiLink extends Equatable {
  const WifiLink({
    this.ssid,
    this.rssiDbm,
    this.linkSpeedMbps,
    this.frequencyMhz,
    this.channel,
    this.standard,
    this.localIp,
    this.ipv6,
    this.gateway,
    this.dns,
  });

  final String? ssid;
  final int? rssiDbm;
  final int? linkSpeedMbps;
  final int? frequencyMhz;
  final int? channel;

  /// `wifi4` … `wifi7` or `legacy`.
  final String? standard;
  final String? localIp;
  final String? ipv6;
  final String? gateway;
  final String? dns;

  /// 0 (poor) to 3 (excellent), from [rssiDbm].
  int? get signalLevel {
    final r = rssiDbm;
    if (r == null) return null;
    return switch (r) {
      >= -55 => 3,
      >= -67 => 2,
      >= -80 => 1,
      _ => 0,
    };
  }

  @override
  List<Object?> get props => [
    ssid,
    rssiDbm,
    linkSpeedMbps,
    frequencyMhz,
    channel,
    standard,
    localIp,
    ipv6,
    gateway,
    dns,
  ];
}

/// The mobile connection.
final class CellularLink extends Equatable {
  const CellularLink({this.carrier, this.technology, this.signalDbm});

  final String? carrier;

  /// `2g`, `3g`, `4g` or `5g`.
  final String? technology;
  final int? signalDbm;

  @override
  List<Object?> get props => [carrier, technology, signalDbm];
}

final class NetworkInfo extends Equatable {
  const NetworkInfo({this.wifi, this.cellular, this.isOnline});

  final WifiLink? wifi;
  final CellularLink? cellular;
  final bool? isOnline;

  @override
  List<Object?> get props => [wifi, cellular, isOnline];
}
