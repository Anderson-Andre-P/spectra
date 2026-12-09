import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/presentation/cpu_cores_naming.dart';

void main() {
  test('names known Arm parts, with or without the 0x prefix', () {
    expect(armCoreName('0xd4e'), 'Cortex-X3');
    expect(armCoreName('D4D'), 'Cortex-A715');
    expect(armCoreName('0xd46'), 'Cortex-A510');
  });

  test('an unknown or missing part has no name', () {
    expect(armCoreName('0xfff'), isNull);
    expect(armCoreName('zz'), isNull);
    expect(armCoreName(null), isNull);
  });
}
