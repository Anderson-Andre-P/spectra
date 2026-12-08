import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/device_overview.dart';
import '../repositories/device_repository.dart';

/// Reads every hardware part at once. A part that fails is left out; only
/// when none can be read is the result a failure. What never changes while
/// the app runs (device, GPU, cameras, display) is read once and kept.
final class ReadOverview implements UseCase<DeviceOverview, NoParams> {
  ReadOverview(this._repository);

  final DeviceRepository _repository;
  final _kept = <String, Object>{};

  Future<T?> _once<T extends Object>(
    String key,
    Future<T> Function() read,
  ) async {
    final kept = _kept[key];
    if (kept is T) return kept;
    final value = await _try(read);
    if (value != null) _kept[key] = value;
    return value;
  }

  Future<T?> _try<T>(Future<T> Function() read) async {
    try {
      return await read();
    } on Object {
      return null;
    }
  }

  @override
  Future<Result<DeviceOverview>> call(NoParams params) async {
    final r = _repository;
    final (device, system, cpu, gpu, memory) = await (
      _once('device', r.device),
      _try(r.system),
      _try(r.cpu),
      _once('gpu', r.gpu),
      _try(r.memory),
    ).wait;
    final (storage, battery, display, camera, thermal) = await (
      _try(r.storage),
      _try(r.battery),
      _once('display', r.display),
      _once('camera', r.camera),
      _try(r.thermal),
    ).wait;
    final overview = DeviceOverview(
      device: device,
      system: system,
      cpu: cpu,
      gpu: gpu,
      memory: memory,
      storage: storage,
      battery: battery,
      display: display,
      camera: camera,
      thermal: thermal,
    );
    return overview.isEmpty
        ? const ResultFailure(UnavailableFailure())
        : Success(overview);
  }
}
