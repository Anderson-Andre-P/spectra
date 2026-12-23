import 'device_strings.dart';
import 'system_strings.dart';

/// Formatting of the redesigned system tabs; a missing reading is
/// [DeviceStrings.unavailable].
abstract final class SystemFormat {
  /// The dessert name Android gave a release, from its API level; `null`
  /// for releases that had none or are not known.
  static String? androidName(int? api) => switch (api) {
    31 || 32 => 'Snow Cone',
    33 => 'Tiramisu',
    34 => 'Upside Down Cake',
    35 => 'Vanilla Ice Cream',
    36 => 'Baklava',
    _ => null,
  };

  /// `2025-11-05` as `Nov 2025`; the text as it came when it is not a date.
  static String patch(SystemStrings s, String? iso) {
    if (iso == null || iso.isEmpty) return DeviceStrings.unavailable;
    final parts = iso.split('-');
    final year = parts.isEmpty ? null : int.tryParse(parts[0]);
    final month = parts.length < 2 ? null : int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) return iso;
    return '${s.monthsShort[month - 1]} $year';
  }

  /// An identifier with all but its last four characters hidden.
  static String masked(String? id) {
    if (id == null || id.isEmpty) return DeviceStrings.unavailable;
    final tail = id.length <= 4 ? id : id.substring(id.length - 4);
    return '•••• $tail';
  }

  /// The share of a bar for a signal in dBm: empty at -120, full at -60.
  static double signalShare(int dbm) => ((dbm + 120) / 60).clamp(0.0, 1.0);
}
