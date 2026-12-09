import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hardware_readings.dart';
import '../repositories/test_hardware_repository.dart';

/// Reads the charger state. Never throws.
final class ReadCharging implements UseCase<ChargingReading, NoParams> {
  const ReadCharging(this._repository);

  final TestHardwareRepository _repository;

  @override
  Future<Result<ChargingReading>> call(NoParams params) async {
    try {
      return Success(await _repository.charging());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
