import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:spectra/core/utils/units.dart';

void main() {
  setUp(() => Intl.defaultLocale = 'pt_BR');
  tearDown(() => Intl.defaultLocale = null);

  test('formats bytes with the right unit and digits', () {
    expect(formatBytes(5200 * 1000 * 1000), '5,2 GB');
    expect(formatBytes(142 * 1000 * 1000 * 1000), '142 GB');
    expect(formatBytes(512 * 1000 * 1000), '512 MB');
    expect(formatBytes(300 * 1000), '300 KB');
    expect(formatBytes(12), '12 B');
  });

  test('rounds a capacity up to the size it is sold as', () {
    expect(formatMarketedBytes(11.2 * 1000 * 1000 * 1000), '12 GB');
    expect(formatMarketedBytes(110 * 1000 * 1000 * 1000), '128 GB');
    expect(formatMarketedBytes(900 * 1000 * 1000 * 1000), '1 TB');
  });

  test('formats frequency', () {
    expect(formatFrequencyKhz(2910000), '2,91 GHz');
    expect(formatFrequencyKhz(400000), '400 MHz');
  });

  test('formats uptime', () {
    expect(formatUptime(const Duration(days: 3, hours: 14)), '3 d 14 h');
    expect(formatUptime(const Duration(hours: 5, minutes: 2)), '5 h 02 min');
    expect(formatUptime(const Duration(minutes: 12)), '12 min');
  });

  test('formats numbers for the active language', () {
    Intl.defaultLocale = 'en_US';
    expect(formatDecimal(5.2), '5.2');
    expect(formatBytes(5200000000), '5.2 GB');
    Intl.defaultLocale = 'pt_BR';
    expect(formatDecimal(5.2), '5,2');
    Intl.defaultLocale = 'es';
    expect(formatDecimal(5.2), '5,2');
  });
}
