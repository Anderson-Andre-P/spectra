import '../../../core/utils/units.dart';
import 'device_strings.dart';

/// Formatting shared by the device screens; every function takes the raw
/// reading and returns the text to show, [DeviceStrings.unavailable] when the
/// reading is missing.
abstract final class DeviceFormat {
  /// `Mali-G715 (rev 1)` as `Mali-G715`: the renderer without the
  /// parenthesised detail some drivers append (it may nest).
  static String? gpuName(String? renderer) {
    final name = renderer?.replaceFirst(_trailingParens, '').trim();
    return name == null || name.isEmpty ? renderer : name;
  }

  static final _trailingParens = RegExp(r'\s*\(.*$');

  static String text(String? v) =>
      v == null || v.isEmpty ? DeviceStrings.unavailable : v;

  static String yesNo(DeviceStrings s, bool? v) => switch (v) {
    true => s.yes,
    false => s.no,
    null => DeviceStrings.unavailable,
  };

  static String supported(DeviceStrings s, bool? v) => switch (v) {
    true => s.supported,
    false => s.notSupported,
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
