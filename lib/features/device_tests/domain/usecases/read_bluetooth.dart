import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/test_hardware_repository.dart';

/// Reads whether the Bluetooth adapter is on. Never throws.
final class ReadBluetooth implements UseCase<bool?, NoParams> {
  const ReadBluetooth(this._repository);

  final TestHardwareRepository _repository;

  @override
  Future<Result<bool?>> call(NoParams params) async {
    try {
      return Success(await _repository.bluetoothOn());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
