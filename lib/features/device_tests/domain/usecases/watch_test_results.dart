import '../repositories/test_results_repository.dart';

/// Emits whenever a result is saved.
final class WatchTestResults {
  const WatchTestResults(this._repository);

  final TestResultsRepository _repository;

  Stream<void> call() => _repository.changes;
}
