import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/sensors_model.dart';

void main() {
  test('parses which sensors exist', () {
    final s = sensorsFromMap({
      'total': 58,
      'available': ['accelerometer', 'light'],
    });
    expect(s.total, 58);
    expect(s.available, ['accelerometer', 'light']);
  });

  test('parses a live event, dropping empty or invalid entries', () {
    final r = readingsFromMap({
      'accelerometer': [0.02, 0.12, 9.81],
      'light': [320],
      'proximity': <Object?>[],
      'gyroscope': 'x',
    });
    expect(r['accelerometer'], [0.02, 0.12, 9.81]);
    expect(r['light'], [320.0]);
    expect(r['proximity'], isNull);
    expect(r['gyroscope'], isNull);
  });
}
