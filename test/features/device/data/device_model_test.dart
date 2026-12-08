import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/device_model.dart';

void main() {
  test('parses the device section', () {
    final d = deviceFromMap({
      'model': 'Pixel 8 Pro',
      'manufacturer': 'google',
      'codename': 'husky',
      'abis': ['arm64-v8a'],
    });
    expect(d.model, 'Pixel 8 Pro');
    expect(d.manufacturerName, 'Google');
    expect(d.abis, ['arm64-v8a']);
  });

  test('an empty manufacturer has no name', () {
    expect(deviceFromMap({'manufacturer': ''}).manufacturerName, isNull);
    expect(deviceFromMap({}).manufacturerName, isNull);
  });

  test('parses the system section and its uptime', () {
    final s = systemFromMap({
      'androidVersion': '15',
      'apiLevel': 35,
      'bootloader': 'locked',
      'isRooted': false,
      'uptimeMs': 90000,
    });
    expect(s.apiLevel, 35);
    expect(s.bootloader, 'locked');
    expect(s.isRooted, false);
    expect(s.uptime, const Duration(seconds: 90));
    expect(systemFromMap({}).uptime, isNull);
  });
}
