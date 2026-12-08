import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/cpu_model.dart';

void main() {
  test('parses the cpu section', () {
    final cpu = cpuFromMap({
      'chipset': 'Tensor G3',
      'is64Bit': true,
      'abis': ['arm64-v8a'],
      'coreCount': 2,
      'cores': [
        {'index': 0, 'minKhz': 400000, 'maxKhz': 2910000, 'curKhz': 1455000},
        {'index': 1, 'minKhz': 400000, 'maxKhz': 1000000, 'curKhz': 1000000},
      ],
    });
    expect(cpu.chipset, 'Tensor G3');
    expect(cpu.cores, hasLength(2));
    expect(cpu.maxFrequencyKhz, 2910000);
    expect(cpu.minFrequencyKhz, 400000);
    expect(cpu.currentFrequencyKhz, 1455000);
  });

  test('usage falls back to the cores speed when not measured', () {
    final cpu = cpuFromMap({
      'cores': [
        {'index': 0, 'maxKhz': 2000, 'curKhz': 1000},
        {'index': 1, 'maxKhz': 2000, 'curKhz': 2000},
      ],
    });
    expect(cpu.usage, 75);
  });

  test('a measured usage wins over the fallback', () {
    expect(cpuFromMap({'usagePercent': 38}).usage, 38);
  });

  test('an empty map gives an empty cpu', () {
    final cpu = cpuFromMap({});
    expect(cpu.cores, isEmpty);
    expect(cpu.usage, isNull);
    expect(cpu.maxFrequencyKhz, isNull);
  });

  test('wrong types are ignored', () {
    expect(cpuFromMap({'chipset': 3, 'cores': 'x'}).chipset, isNull);
  });
}
