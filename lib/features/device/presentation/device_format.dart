import '../../../core/utils/units.dart';
import 'device_strings.dart';

/// Formatting shared by the device screens; every function takes the raw
/// reading and returns the text to show, [DeviceStrings.unavailable] when the
/// reading is missing.
abstract final class DeviceFormat {
  static String text(String? v) =>
      v == null || v.isEmpty ? DeviceStrings.unavailable : v;

  static String yesNo(bool? v) => switch (v) {
    true => DeviceStrings.yes,
    false => DeviceStrings.no,
    null => DeviceStrings.unavailable,
  };

  static String supported(bool? v) => switch (v) {
    true => DeviceStrings.supported,
    false => DeviceStrings.notSupported,
    null => DeviceStrings.unavailable,
  };

  static String percent(num? v, {int digits = 0}) => v == null
      ? DeviceStrings.unavailable
      : '${formatDecimal(v, digits: digits)}%';

  static String bytes(num? v) =>
      v == null ? DeviceStrings.unavailable : formatBytes(v);

  static String megabytes(int? mb) =>
      mb == null ? DeviceStrings.unavailable : '$mb MB';

  static String frequencyKhz(int? khz) =>
      khz == null ? DeviceStrings.unavailable : formatFrequencyKhz(khz);

  static String frequencyMhz(double? mhz) =>
      mhz == null ? DeviceStrings.unavailable : formatFrequencyKhz(mhz * 1000);

  static String celsius(double? v, {int digits = 0}) => v == null
      ? DeviceStrings.unavailable
      : '${formatDecimal(v, digits: digits)} °C';

  static String list(List<String> v) =>
      v.isEmpty ? DeviceStrings.unavailable : v.join(', ');
}
