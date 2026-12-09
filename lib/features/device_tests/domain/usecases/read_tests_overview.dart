import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/tests_overview.dart';
import '../repositories/test_capabilities_repository.dart';
import '../repositories/test_results_repository.dart';

/// Reads the stored results and what the phone can run. Never throws.
final class ReadTestsOverview implements UseCase<TestsOverview, NoParams> {
  const ReadTestsOverview(this._results, this._capabilities);

  final TestResultsRepository _results;
  final TestCapabilitiesRepository _capabilities;

  @override
  Future<Result<TestsOverview>> call(NoParams params) async {
    try {
      final (runs, capabilities) = await (
        _results.all(),
        _capabilities.read(),
      ).wait;
      return Success(TestsOverview(runs: runs, capabilities: capabilities));
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
