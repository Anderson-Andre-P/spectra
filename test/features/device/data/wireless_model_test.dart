import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/wireless_model.dart';

void main() {
  test('parses the nested radios', () {
    final w = wirelessFromMap({
      'bluetooth': {'supported': true, 'enabled': true, 'version': '5.0'},
      'nfc': {'supported': true, 'enabled': false},
      'usb': {'host': true},
      'wifi': {'supported': true, 'enabled': true},
      'locationEnabled': false,
      'uwb': true,
      'simSlots': 2,
      'gnss': ['GPS', 'Galileo'],
    });
    expect(w.bluetoothVersion, '5.0');
    expect(w.nfcEnabled, false);
    expect(w.wifiEnabled, true);
    expect(w.locationEnabled, false);
    expect(w.usbHost, true);
    expect(w.usbAccessory, isNull);
    expect(w.gnss, ['GPS', 'Galileo']);
    expect(w.simSlots, 2);
  });

  test('an empty section has nothing set', () {
    final w = wirelessFromMap({});
    expect(w.bluetoothSupported, isNull);
    expect(w.gnss, isEmpty);
  });
}
