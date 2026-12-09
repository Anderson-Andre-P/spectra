import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/hardware_readings.dart';
import '../repositories/test_hardware_repository.dart';

/// Shows the system fingerprint prompt. Never throws.
final class AuthenticateFingerprint
    implements UseCase<BiometricOutcome, BiometricPromptText> {
  const AuthenticateFingerprint(this._repository);

  final TestHardwareRepository _repository;

  @override
  Future<Result<BiometricOutcome>> call(BiometricPromptText params) async {
    try {
      return Success(await _repository.authenticate(params));
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
