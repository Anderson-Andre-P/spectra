import '../../domain/entities/display_info.dart';
import 'map_reader.dart';

/// Builds a [DisplayInfo] from the native `display` section.
DisplayInfo displayFromMap(Map<String, Object?> raw) {
  final m = MapReader(raw);
  return DisplayInfo(
    widthPx: m.integer('widthPx'),
    heightPx: m.integer('heightPx'),
    densityDpi: m.integer('densityDpi'),
    xdpi: m.decimal('xdpi'),
    ydpi: m.decimal('ydpi'),
    refreshRateHz: m.decimal('refreshRateHz'),
    supportedRefreshRatesHz: m.doubles('supportedRefreshRatesHz'),
    hdrTypes: m.strings('hdrTypes'),
    isWideColorGamut: m.boolean('isWideColorGamut'),
    brightnessPercent: m.decimal('brightnessPercent'),
    adaptiveBrightness: m.boolean('adaptiveBrightness'),
    peakLuminanceNits: m.decimal('peakLuminanceNits'),
    screenTimeoutMs: m.integer('screenTimeoutMs'),
  );
}
