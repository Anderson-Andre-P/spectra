import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';

CpuCore _core(int i, int max, int cur, {bool? online}) =>
    CpuCore(index: i, maxKhz: max, curKhz: cur, online: online);

void main() {
  final cpu = CpuInfo(
    cores: [
      _core(0, 1000, 500),
      _core(1, 2000, 2000),
      _core(2, 2000, 1000),
      _core(3, 2000, 0, online: false),
    ],
  );

  test('groups the cores by top speed, fastest group first', () {
    final groups = cpu.coreGroups;
    expect(groups.map((g) => g.map((c) => c.index)), [
      [1, 2, 3],
      [0],
    ]);
  });

  test('the group load is the mean speed of its online cores, in percent', () {
    expect(cpu.groupLoadPercent(0), 75);
    expect(cpu.groupLoadPercent(1), 50);
  });

  test('a group that does not exist or has no reading has no load', () {
    expect(cpu.groupLoadPercent(2), isNull);
    expect(const CpuInfo().groupLoadPercent(0), isNull);
    expect(
      CpuInfo(cores: [_core(0, 1000, 0, online: false)]).groupLoadPercent(0),
      isNull,
    );
  });
}
