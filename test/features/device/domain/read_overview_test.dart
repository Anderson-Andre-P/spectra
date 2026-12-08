import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/error/app_exception.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/features/device/domain/entities/cpu_info.dart';
import 'package:spectra/features/device/domain/entities/device_info.dart';
import 'package:spectra/features/device/domain/repositories/device_repository.dart';
import 'package:spectra/features/device/domain/usecases/read_overview.dart';

class _Repo implements DeviceRepository {
  _Repo({this.failEverything = false});

  final bool failEverything;
  var deviceReads = 0;
  var cpuReads = 0;

  @override
  Future<DeviceInfo> device() async {
    deviceReads++;
    if (failEverything) throw const UnavailableException('x');
    return const DeviceInfo(model: 'Pixel');
  }

  @override
  Future<CpuInfo> cpu() async {
    cpuReads++;
    if (failEverything) throw const UnavailableException('x');
    return const CpuInfo(chipset: 'Tensor');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Never>.error(const UnavailableException('not faked'));
}

void main() {
  test('keeps the parts it could read and drops the others', () async {
    final result = await ReadOverview(_Repo())(const NoParams());
    final overview = (result as Success).value;
    expect(overview.device?.model, 'Pixel');
    expect(overview.cpu?.chipset, 'Tensor');
    expect(overview.gpu, isNull);
  });

  test('fails only when nothing can be read', () async {
    final result = await ReadOverview(_Repo(failEverything: true))(
      const NoParams(),
    );
    expect((result as ResultFailure).failure, const UnavailableFailure());
  });

  test('reads what never changes once and the live parts every time', () async {
    final repo = _Repo();
    final usecase = ReadOverview(repo);
    await usecase(const NoParams());
    await usecase(const NoParams());
    expect(repo.deviceReads, 1);
    expect(repo.cpuReads, 2);
  });

  test('retries a static part that failed', () async {
    final repo = _Repo(failEverything: true);
    final usecase = ReadOverview(repo);
    await usecase(const NoParams());
    await usecase(const NoParams());
    expect(repo.deviceReads, 2);
  });
}
