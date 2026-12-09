import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hardware_readings.dart';
import '../repositories/test_hardware_repository.dart';

/// Live light, proximity and acceleration readings. Stream errors are the
/// caller's to handle.
final class WatchTestSensors {
  const WatchTestSensors(this._repository);

  final TestHardwareRepository _repository;

  Stream<SensorSample> call() => _repository.sensors();
}

/// The proximity sensor's maximum range in cm; `null` without one.
/// Never throws.
final class ReadProximityRange implements UseCase<double?, NoParams> {
  const ReadProximityRange(this._repository);

  final TestHardwareRepository _repository;

  @override
  Future<Result<double?>> call(NoParams params) async {
    try {
      return Success(await _repository.proximityMaxCm());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
