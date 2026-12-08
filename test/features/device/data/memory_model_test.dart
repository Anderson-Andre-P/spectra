import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/memory_model.dart';

void main() {
  test('computes used memory and its ratio', () {
    final mem = memoryFromMap({'totalBytes': 1000, 'availableBytes': 750});
    expect(mem.usedBytes, 250);
    expect(mem.usedRatio, .25);
  });

  test('computes swap in use', () {
    final mem = memoryFromMap({'swapTotalBytes': 400, 'swapFreeBytes': 300});
    expect(mem.swapUsedBytes, 100);
    expect(mem.swapUsedRatio, .25);
  });

  test('missing values stay null, a zero swap has no ratio', () {
    final mem = memoryFromMap({'swapTotalBytes': 0, 'swapFreeBytes': 0});
    expect(mem.usedRatio, isNull);
    expect(mem.swapUsedRatio, isNull);
  });
}
