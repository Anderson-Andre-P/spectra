import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/test_run.dart';
import '../repositories/test_results_repository.dart';

/// Saves the last run of a test. Never throws.
final class SaveTestResult implements UseCase<void, TestRun> {
  const SaveTestResult(this._repository);

  final TestResultsRepository _repository;

  @override
  Future<Result<void>> call(TestRun params) async {
    try {
      await _repository.save(params);
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
