import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/test_access.dart';
import '../repositories/test_signals_repository.dart';

/// Where a permission stands now, without asking. Never throws.
final class CheckTestAccess implements UseCase<TestAccess, TestPermission> {
  const CheckTestAccess(this._repository);

  final TestSignalsRepository _repository;

  @override
  Future<Result<TestAccess>> call(TestPermission params) async {
    try {
      return Success(await _repository.access(params));
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

/// Shows the system prompt for a permission. Call it only after the app's
/// own dialog. Never throws.
final class RequestTestAccess implements UseCase<TestAccess, TestPermission> {
  const RequestTestAccess(this._repository);

  final TestSignalsRepository _repository;

  @override
  Future<Result<TestAccess>> call(TestPermission params) async {
    try {
      return Success(await _repository.request(params));
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}

/// Opens the app's system settings, where a blocked permission is granted.
/// Never throws.
final class OpenTestSettings implements UseCase<void, NoParams> {
  const OpenTestSettings(this._repository);

  final TestSignalsRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) async {
    try {
      await _repository.openAppSettings();
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
