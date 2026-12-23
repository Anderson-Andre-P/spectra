import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/network_model.dart';

void main() {
  test('parses wifi and cellular', () {
    final n = networkFromMap({
      'isOnline': true,
      'wifi': {
        'ssid': 'Home 5G',
        'rssiDbm': -52,
        'linkSpeedMbps': 866,
        'channel': 36,
        'standard': 'wifi7',
        'ipv6': 'fe80::1',
        'gateway': '192.168.0.1',
      },
      'cellular': {'carrier': 'T-Mobile', 'technology': '5g'},
    });
    expect(n.isOnline, true);
    expect(n.wifi?.ssid, 'Home 5G');
    expect(n.wifi?.signalLevel, 3);
    expect(n.wifi?.ipv6, 'fe80::1');
    expect(n.wifi?.gateway, '192.168.0.1');
    expect(n.cellular?.technology, '5g');
  });

  test('buckets the wifi signal', () {
    int? level(int dbm) => networkFromMap({
      'wifi': {'rssiDbm': dbm},
    }).wifi?.signalLevel;
    expect(level(-60), 2);
    expect(level(-75), 1);
    expect(level(-90), 0);
  });

  test('a link that is absent stays null', () {
    final n = networkFromMap({'isOnline': false});
    expect(n.wifi, isNull);
    expect(n.cellular, isNull);
  });
}
