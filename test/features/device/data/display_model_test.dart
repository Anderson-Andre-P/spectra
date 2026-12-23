import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/display_model.dart';

void main() {
  final d = displayFromMap({
    'widthPx': 1344,
    'heightPx': 2992,
    'densityDpi': 489,
    'xdpi': 489.0,
    'ydpi': 489.0,
    'refreshRateHz': 120,
    'supportedRefreshRatesHz': [60, 120],
    'hdrTypes': ['hdr10_plus'],
  });

  test('parses the display section', () {
    expect(d.widthPx, 1344);
    expect(d.supportedRefreshRatesHz, [60.0, 120.0]);
    expect(d.hdrTypes, ['hdr10_plus']);
  });

  test('derives size, aspect and density bucket', () {
    expect(d.diagonalInches, closeTo(6.7, .05));
    expect(d.aspectRatio, '20:9');
    expect(d.densityBucket, 'xxxhdpi');
  });

  test('without data there is nothing derived', () {
    final e = displayFromMap({});
    expect(e.diagonalInches, isNull);
    expect(e.aspectRatio, isNull);
    expect(e.densityBucket, isNull);
  });

  test('reads adaptive brightness and the peak luminance', () {
    final e = displayFromMap({
      'adaptiveBrightness': true,
      'peakLuminanceNits': 2400,
      'xdpi': 400.0,
      'ydpi': 400.0,
    });
    expect(e.adaptiveBrightness, isTrue);
    expect(e.peakLuminanceNits, 2400);
    expect(e.pixelsPerInch, 400);
    expect(displayFromMap({}).pixelsPerInch, isNull);
  });
}
