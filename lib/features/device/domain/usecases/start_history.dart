import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/history_repository.dart';

/// Starts the background history recording when the user keeps it on.
/// Never throws.
final class StartHistory implements UseCase<void, NoParams> {
  const StartHistory(this._repository);

  final HistoryRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) async {
    try {
      await _repository.start();
      return const Success<void>(null);
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
