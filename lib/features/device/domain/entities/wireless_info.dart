import 'package:equatable/equatable.dart';

/// Radios and ports.
final class WirelessInfo extends Equatable {
  const WirelessInfo({
    this.bluetoothSupported,
    this.bluetoothEnabled,
    this.bluetoothLe,
    this.bluetoothVersion,
    this.nfcSupported,
    this.nfcEnabled,
    this.wifiSupported,
    this.wifiEnabled,
    this.locationEnabled,
    this.uwb,
    this.wifiDirect,
    this.infrared,
    this.usbHost,
    this.usbAccessory,
    this.simSlots,
    this.hasEsim,
    this.gnss = const [],
    this.visibleSatellites,
    this.usedSatellites,
  });

  final bool? bluetoothSupported;
  final bool? bluetoothEnabled;
  final bool? bluetoothLe;
  final String? bluetoothVersion;
  final bool? nfcSupported;
  final bool? nfcEnabled;
  final bool? wifiSupported;
  final bool? wifiEnabled;

  /// Location services (GPS) switched on.
  final bool? locationEnabled;
  final bool? uwb;
  final bool? wifiDirect;
  final bool? infrared;
  final bool? usbHost;
  final bool? usbAccessory;
  final int? simSlots;
  final bool? hasEsim;
  final List<String> gnss;
  final int? visibleSatellites;
  final int? usedSatellites;

  @override
  List<Object?> get props => [
    bluetoothSupported,
    bluetoothEnabled,
    bluetoothLe,
    bluetoothVersion,
    nfcSupported,
    nfcEnabled,
    wifiSupported,
    wifiEnabled,
    locationEnabled,
    uwb,
    wifiDirect,
    infrared,
    usbHost,
    usbAccessory,
    simSlots,
    hasEsim,
    gnss,
    visibleSatellites,
    usedSatellites,
  ];
}
