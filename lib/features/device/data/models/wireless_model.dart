import '../../domain/entities/wireless_info.dart';
import 'map_reader.dart';

/// Builds a [WirelessInfo] from the native `wireless` section.
WirelessInfo wirelessFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  final bt = m.map('bluetooth');
  final nfc = m.map('nfc');
  final wifi = m.map('wifi');
  final usb = m.map('usb');
  return WirelessInfo(
    bluetoothSupported: bt.boolean('supported'),
    bluetoothEnabled: bt.boolean('enabled'),
    bluetoothLe: bt.boolean('le'),
    bluetoothVersion: bt.str('version'),
    bluetoothLeAudio: bt.boolean('leAudio'),
    nfcSupported: nfc.boolean('supported'),
    nfcEnabled: nfc.boolean('enabled'),
    nfcHce: nfc.boolean('hce'),
    wifiSupported: wifi.boolean('supported'),
    wifiEnabled: wifi.boolean('enabled'),
    wifiMaxStandard: wifi.str('maxStandard'),
    locationEnabled: m.boolean('locationEnabled'),
    uwb: m.boolean('uwb'),
    wifiDirect: m.boolean('wifiDirect'),
    infrared: m.boolean('infrared'),
    usbHost: usb.boolean('host'),
    usbAccessory: usb.boolean('accessory'),
    simSlots: m.integer('simSlots'),
    hasEsim: m.boolean('hasEsim'),
    gnss: m.strings('gnss'),
    visibleSatellites: m.integer('visibleSatellites'),
    usedSatellites: m.integer('usedSatellites'),
  );
}
