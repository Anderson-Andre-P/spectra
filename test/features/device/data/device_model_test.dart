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

  test('parses the fingerprint, chip, memory and screen of the device', () {
    final d = deviceFromMap({
      'fingerprint': 'google/husky/husky:15/AP3A:user/release-keys',
      'socModel': 'Tensor G3',
      'ramBytes': 12884901888,
      'screenWidthPx': 1344,
      'screenHeightPx': 2992,
      'densityDpi': 489,
    });
    expect(d.fingerprint, startsWith('google/husky'));
    expect(d.socModel, 'Tensor G3');
    expect(d.ramBytes, 12884901888);
    expect(
      (d.screenWidthPx, d.screenHeightPx, d.densityDpi),
      (1344, 2992, 489),
    );
    expect(deviceFromMap({}).socModel, isNull);
  });

  test('parses verified boot and encryption', () {
    final s = systemFromMap({'verifiedBoot': 'green', 'encryption': 'file'});
    expect((s.verifiedBoot, s.encryption), ('green', 'file'));
    expect(systemFromMap({}).encryption, isNull);
  });
}
