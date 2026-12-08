import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/tests_model.dart';

void main() {
  test('parses the capability checks', () {
    final t = testsFromMap({
      'display': true,
      'multitouchPoints': 10,
      'vibration': false,
      'volumeButtons': null,
    });
    expect(t.display, true);
    expect(t.multitouchPoints, 10);
    expect(t.vibration, false);
    expect(t.volumeButtons, isNull);
    expect(t.fingerprint, isNull);
  });
}
