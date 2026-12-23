import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/data/models/cpu_model.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';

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

  test('the core speeds never stand in for a usage the platform did not '
      'give', () {
    final cpu = cpuFromMap({
      'cores': [
        {'index': 0, 'maxKhz': 2000000, 'curKhz': 1000000},
        {'index': 1, 'maxKhz': 2000000, 'curKhz': 2000000},
      ],
    });
    expect(cpu.usagePercent, isNull);
    expect(cpu.cores.map((c) => c.load), [.5, 1]);
  });

  test('the clocks of a core with an implausible limit (an emulator) are '
      'dropped, not shown as 0 MHz and a made-up load', () {
    final cpu = cpuFromMap({
      'cores': [
        {'index': 0, 'minKhz': 1, 'maxKhz': 2, 'curKhz': 1},
      ],
    });
    final core = cpu.cores.single;
    expect([core.minKhz, core.maxKhz, core.curKhz], [null, null, null]);
    expect(core.load, isNull);
    expect(cpu.maxFrequencyKhz, isNull);
  });

  test('reads the usage the platform gives', () {
    expect(cpuFromMap({'usagePercent': 38}).usagePercent, 38);
  });

  test('reads where the usage comes from', () {
    expect(
      cpuFromMap({'usagePercent': 38, 'usageSource': 'stat'}).usageSource,
      CpuUsageSource.stat,
    );
    expect(
      cpuFromMap({'usagePercent': 41, 'usageSource': 'frequency'}).usageSource,
      CpuUsageSource.frequency,
    );
    expect(
      cpuFromMap({'usagePercent': 3, 'usageSource': 'process'}).usageSource,
      CpuUsageSource.process,
    );
  });

  test('a missing or unknown usage source is null', () {
    expect(cpuFromMap({}).usageSource, isNull);
    expect(cpuFromMap({'usageSource': 'magic'}).usageSource, isNull);
    expect(cpuFromMap({'usageSource': 3}).usageSource, isNull);
  });

  test('an empty map gives an empty cpu', () {
    final cpu = cpuFromMap({});
    expect(cpu.cores, isEmpty);
    expect(cpu.usagePercent, isNull);
    expect(cpu.maxFrequencyKhz, isNull);
  });

  test('wrong types are ignored', () {
    expect(cpuFromMap({'chipset': 3, 'cores': 'x'}).chipset, isNull);
  });
}
