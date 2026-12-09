import 'package:intl/intl.dart';

/// A number already formatted for the active language and its unit: `('5,2', 'GB')`.
typedef Quantity = (String value, String unit);

/// `5.20` for `5.2` with two digits, formatted for the active language
/// (`Intl.defaultLocale`): `5,20` in pt-BR and es. No decimals when [digits]
/// is 0.
String formatDecimal(num value, {int digits = 1}) {
  final f = NumberFormat.decimalPatternDigits(decimalDigits: digits);
  return f.format(value);
}

const _gb = 1000 * 1000 * 1000;
const _mb = 1000 * 1000;
const _kb = 1000;

/// Bytes as `142 GB`, `512 MB` or `300 KB`: whole numbers from 100 up,
/// otherwise one decimal (`5.2 GB`, `5,2 GB` in pt-BR), formatted for the
/// active language.
Quantity splitBytes(num bytes) {
  final (div, unit) = switch (bytes) {
    >= _gb => (_gb, 'GB'),
    >= _mb => (_mb, 'MB'),
    >= _kb => (_kb, 'KB'),
    _ => (1, 'B'),
  };
  final v = bytes / div;
  return (formatDecimal(v, digits: v >= 100 || div == 1 ? 0 : 1), unit);
}

String formatBytes(num bytes) {
  final (v, u) = splitBytes(bytes);
  return '$v $u';
}

const _marketed = [1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48, 64, 128, 256, 512];

/// The size a phone is sold as: usable bytes round up to the next common
/// capacity (`11,2 GB` of RAM is a `12 GB` phone, `110 GB` is `128 GB`).
String formatMarketedBytes(num bytes) {
  final gb = bytes / _gb;
  final size = _marketed.firstWhere((s) => s >= gb, orElse: () => 1024);
  return size >= 1024 ? '1 TB' : '$size GB';
}

/// Frequency in kHz as `2,91 GHz` or `400 MHz`.
String formatFrequencyKhz(num khz) => khz >= 1000 * 1000
    ? '${formatDecimal(khz / (1000 * 1000), digits: 2)} GHz'
    : '${formatDecimal(khz / 1000, digits: 0)} MHz';

/// `3 d 14 h`, `5 h 02 min` or `12 min`.
String formatUptime(Duration d) {
  if (d.inDays > 0) return '${d.inDays} d ${d.inHours % 24} h';
  if (d.inHours > 0) {
    return '${d.inHours} h ${(d.inMinutes % 60).toString().padLeft(2, '0')} min';
  }
  return '${d.inMinutes} min';
}
