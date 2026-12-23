import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/signal_readings.dart';
import '../repositories/test_signals_repository.dart';

/// Scans for nearby Wi-Fi networks, strongest first. Never throws.
final class ScanWifi implements UseCase<List<WifiNetwork>, NoParams> {
  const ScanWifi(this._repository);

  final TestSignalsRepository _repository;

  @override
  Future<Result<List<WifiNetwork>>> call(NoParams params) async {
    try {
      return Success(await _repository.scanWifi());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
