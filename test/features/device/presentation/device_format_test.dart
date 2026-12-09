import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:spectra/features/device/presentation/device_format.dart';
import 'package:spectra/features/device/presentation/device_strings.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';

void main() {
  setUp(() => Intl.defaultLocale = 'pt_BR');
  tearDown(() => Intl.defaultLocale = null);

  test('formats readings and falls back to a dash', () {
    expect(DeviceFormat.percent(38), '38%');
    expect(DeviceFormat.percent(31.44, digits: 1), '31,4%');
    expect(DeviceFormat.celsius(41), '41 °C');
    expect(DeviceFormat.frequencyKhz(2910000), '2,91 GHz');
    expect(DeviceFormat.frequencyMhz(848), '848 MHz');
    expect(DeviceFormat.megabytes(512), '512 MB');
    expect(DeviceFormat.list(['a', 'b']), 'a, b');
  });

  test('a missing reading is a dash', () {
    for (final v in [
      DeviceFormat.percent(null),
      DeviceFormat.celsius(null),
      DeviceFormat.frequencyKhz(null),
      DeviceFormat.frequencyMhz(null),
      DeviceFormat.bytes(null),
      DeviceFormat.megabytes(null),
      DeviceFormat.text(null),
      DeviceFormat.text(''),
      DeviceFormat.yesNo(const DeviceStringsPt(), null),
      DeviceFormat.supported(const DeviceStringsPt(), null),
      DeviceFormat.list([]),
    ]) {
      expect(v, DeviceStrings.unavailable);
    }
  });

  test('yes/no and supported', () {
    expect(
      DeviceFormat.yesNo(const DeviceStringsPt(), true),
      const DeviceStringsPt().yes,
    );
    expect(
      DeviceFormat.yesNo(const DeviceStringsPt(), false),
      const DeviceStringsPt().no,
    );
    expect(
      DeviceFormat.supported(const DeviceStringsPt(), true),
      const DeviceStringsPt().supported,
    );
    expect(
      DeviceFormat.supported(const DeviceStringsPt(), false),
      const DeviceStringsPt().notSupported,
    );
  });
}
