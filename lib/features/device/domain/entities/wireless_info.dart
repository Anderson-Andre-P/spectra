import 'package:equatable/equatable.dart';

/// Radios and ports.
final class WirelessInfo extends Equatable {
  const WirelessInfo({
    this.bluetoothSupported,
    this.bluetoothEnabled,
    this.bluetoothLe,
    this.bluetoothVersion,
    this.bluetoothLeAudio,
    this.nfcSupported,
    this.nfcEnabled,
    this.nfcHce,
    this.wifiSupported,
    this.wifiEnabled,
    this.wifiMaxStandard,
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
  final bool? bluetoothLeAudio;
  final bool? nfcSupported;
  final bool? nfcEnabled;

  /// Host card emulation (paying by phone).
  final bool? nfcHce;
  final bool? wifiSupported;
  final bool? wifiEnabled;

  /// The newest generation the radio supports, `wifi4` … `wifi7`.
  final String? wifiMaxStandard;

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
    bluetoothLeAudio,
    nfcSupported,
    nfcEnabled,
    nfcHce,
    wifiSupported,
    wifiEnabled,
    wifiMaxStandard,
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
