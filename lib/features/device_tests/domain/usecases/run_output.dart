import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hardware_readings.dart';
import '../repositories/test_hardware_repository.dart';

/// Sends one command to the hardware under test. Never throws.
final class RunOutput implements UseCase<void, OutputCommand> {
  const RunOutput(this._repository);

  final TestHardwareRepository _repository;

  @override
  Future<Result<void>> call(OutputCommand params) async {
    try {
      await _repository.run(params);
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
