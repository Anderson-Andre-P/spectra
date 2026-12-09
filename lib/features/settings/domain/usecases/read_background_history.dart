import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/background_history_repository.dart';

/// Reads whether the background history is on. Never throws.
final class ReadBackgroundHistory implements UseCase<bool, NoParams> {
  const ReadBackgroundHistory(this._repository);

  final BackgroundHistoryRepository _repository;

  @override
  Future<Result<bool>> call(NoParams params) async {
    try {
      return Success(await _repository.isEnabled());
    } on Object catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
